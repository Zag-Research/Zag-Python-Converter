"
I am the ZagTSConverter for string literals.
"
Class {
	#name : 'ZagTSStringConverter',
	#superclass : 'ZagTSConverter',
	#category : 'Zag-FromPython-AST',
	#package : 'Zag-FromPython',
	#tag : 'AST'
}

{ #category : 'constants' }
ZagTSStringConverter class >> basicEscapes [
	"Return all basic (i.e. doesn't take an 'argument') Python escape sequences."
	"This is a dictionary mapping the character after the backslash to the Smalltalk equivalent."
	^{
		$' -> $'. $" -> $". $\ -> $\. Character cr -> ''. "TODO allow \ to escape a full \r\n"
		$a -> 7 asCharacter. $b -> Character backspace. $f -> 12 asCharacter.
		$n -> Character lf. $r -> Character cr. $t -> Character tab. $v -> 11 asCharacter.
	} asDictionary
]

{ #category : 'constants' }
ZagTSStringConverter class >> fStringConversions [
	"The possible conversion types for format strings."
	^{ 's' -> #str. 'r' -> #repr. 'a' -> #ascii } asDictionary
]

{ #category : 'constants' }
ZagTSStringConverter class >> hexEscapeSizes [
	^{ $x -> 2. $u -> 4. $U -> 8 } asDictionary
]

{ #category : 'parsing' }
ZagTSStringConverter class >> parseEscape: escape [
	"Parses a Python escape sequence (excluding the backslash), returning the Smalltalk equivalent."
	"If the sequence is incomplete, return nil.  If it is invalid, raise an error."
	(escape allSatisfy: [ :c | '01234567' includes: c ])
		ifTrue: [ ^self parseEscape: escape expectedLength: 3 base: 8 ].
	self hexEscapeSizes at: escape first ifPresent: [ :size |
		(escape allButFirstDo: [ :c | c hexDigitValue ifNil: [ self error: 'Invalid hex escape' ] ]).
		^self parseEscape: escape allButFirst expectedLength: size base: 16 ].
	escape first = $N ifTrue: [ ^self parseNamed: escape ].
	^self basicEscapes at: escape first ifAbsent: [ self error: 'Invalid or unimplemented escape sequence.' ]
]

{ #category : 'parsing' }
ZagTSStringConverter class >> parseEscape: escape expectedLength: length base: base [
	^escape size = length ifTrue: [ | unicodeValue |
		unicodeValue := Integer readFrom: escape base: base.
		Character value: unicodeValue
	] ifFalse: [ nil ].
]

{ #category : 'parsing' }
ZagTSStringConverter class >> parseLiteral: aString [
	"Parses a Python string literal, converting all escape sequences into Unicode characters."
	| escape unescaped |
	escape := WriteStream on: OrderedCollection new.
	^String streamContents: [ :stream | aString do: [ :char |
		escape isEmpty ifFalse: [
			escape nextPut: char.
			unescaped := self parseEscape: (String newFrom: escape contents) allButFirst.
			unescaped ifNotNil: [ stream << unescaped. escape := WriteStream on: OrderedCollection new ]
		] ifTrue: [
			char = $\
				ifTrue: [ escape nextPut: $\ ]
				ifFalse: [ stream nextPut: char. char = $' ifTrue: [ stream nextPut: $' ] ]
		]
	] ].
]

{ #category : 'parsing' }
ZagTSStringConverter class >> parseNamed: escape [
	"Parse a Unicode named character (\N{...}) escape sequence."
	| unicodeName |
	escape size < 3 ifTrue: [ ^nil ].
	((escape at: 2) = ${ and: [ escape last = $} ]) ifFalse: [ ^nil ].
	unicodeName := escape copyFrom: 3 to: escape size - 1.
	^UnicodeLookup
		characterNamed: unicodeName
		ifPresent: #yourself
		ifAbsent: [ self error: 'Invalid character name' ].
]

{ #category : 'class initialization' }
ZagTSStringConverter class >> putRules: aClass [
	"Add all of my conversion rules to aClass using its at:putRule: message."
	"This message will be called once for each subclass of ZagSendConverter on initialization."
	aClass at: #string putRule: self new
]

{ #category : 'parsing' }
ZagTSStringConverter class >> stringType: prefix [
	"Determines the type of a string literal based on its prefix.  Returns a set of type symbols."
	| aZagTSNode |
	aZagTSNode := self new.
	(#( 'bf' 'bt' 'ft' ) anySatisfy: [ :str | prefix asLowercase sorted includesSubstring: str ])
		ifTrue: [ aZagTSNode error: 'Invalid string prefix' ].
	^(prefix asLowercase reject: [ :char | char = $u ]) collect: [ :char | {
		char = $b -> #Bytes.
		char = $r -> #Raw.
		char = $f -> #Formatted.
		char = $t -> #Template.
		true -> [ self error: 'Unrecognized character' ] } switch ] as: Set
]

{ #category : 'converting' }
ZagTSStringConverter >> convertToZagAST: aZagTSNode [
	| pythonPrefix stringType parts pythonString |
	pythonPrefix := (aZagTSNode >> 1) sourcePart trimRight: [ :c | '''"' includes: c ].
	stringType := self class stringType: pythonPrefix.
	parts := aZagTSNode children copyFrom: 2 to: aZagTSNode childrenCount - 1.
	(stringType includes: #Formatted) ifTrue: [ ^self formattedToZagAST: parts type: stringType ].
	(stringType includes: #Template) ifTrue: [ ^self templateToZagAST: parts type: stringType ].
	pythonString := (aZagTSNode >> 2) sourcePart.
	^self stringContentToZagAST: pythonString type: stringType.
]

{ #category : 'converting' }
ZagTSStringConverter >> formatStringToZagAST: aZagTSNode [
	| pythonToParse |
	pythonToParse := 'f"',aZagTSNode sourcePart allButFirst,'"'.
	^((ZagTSNode newRoot: pythonToParse) >> 1) asZagASTNode.
]

{ #category : 'converting' }
ZagTSStringConverter >> formattedToZagAST: stringParts type: stringType [
	^(stringParts collect: [ :part |
		{
			#string_content -> [ :p | self stringContentToZagAST: p sourcePart type: stringType ].
			#interpolation -> [ :p | self interpolationToZagAST: p ].
		} asDictionary
			at: part tsNodeType
			ifPresent: [ :b | b value: part ]
			ifAbsent: [ self error: 'Unrecognized type for string child' ]
	]) reduceLeft: [ :accum :part | ASSend target: accum selector: #, args: { part } ]
]

{ #category : 'converting' }
ZagTSStringConverter >> interpolationToTemplateZagAST: aZagTSNode [
	^ASSend target: (ASRef variable: #PythonStringInterpolation) selector: #value:sourcePart: args: {
		(aZagTSNode >> 1) asZagASTNode.
		ASLiteral literal: aZagTSNode sourcePart allButFirst allButLast.
	}
]

{ #category : 'converting' }
ZagTSStringConverter >> interpolationToZagAST: aZagTSNode [
	| conversion format |
	aZagTSNode childrenCount = 1
		ifTrue: [ ^ASSend target: (aZagTSNode >> 1) asZagASTNode selector: #asString ].
	conversion := nil. format := ''.
	aZagTSNode children allButFirstDo: [ :each |
		each tsNodeType = #type_conversion
			ifTrue: [ conversion := ASLiteral literal: (self class fStringConversions
				at: each sourcePart allButFirst ifAbsent: [ self error: 'Invalid conversion type' ]) ].
		each tsNodeType = #format_specifier
			ifTrue: [ format := self formatStringToZagAST: each ]].
	^conversion
		ifNil: [ ASSend target: (ASRef variable: #PythonStringFormatter) selector: #fromString:format: args: { 
			format. (aZagTSNode >> 1) asZagASTNode }]
		ifNotNil: [ ASSend target: (ASRef variable: #PythonStringFormatter) selector: #fromString:conversionType:format: args: { 
			format. conversion. (aZagTSNode >> 1) asZagASTNode }]
]

{ #category : 'converting' }
ZagTSStringConverter >> stringContentToZagAST: pythonString type: stringType [
	"Converts a Python string literal with the provided type to a Zag AST."
	| smalltalkString literal |
	smalltalkString := (stringType includes: #Raw)
		ifTrue: [ pythonString replaceAll: '''' with: '''''' ]
		ifFalse: [ self class parseLiteral: pythonString ].
	literal := ASLiteral literal: smalltalkString.
	^(stringType includes: #Bytes)
		ifTrue: [
			(smalltalkString do: [ :c | c charCode >= 16r100
				ifTrue: [ self error: ('Invalid character for bytes literal: $c' format: { c }) ] ]).
			ASSend target: (ASSend target: literal selector: #asByteArray args: #())
				selector: #immutableView args: #()
		] ifFalse: [ literal ].
]

{ #category : 'converting' }
ZagTSStringConverter >> templateToZagAST: stringParts type: stringType [
	^ASSend target: (ASRef variable: #PythonStringTemplate) selector: #parts: args: {
		ASArray statements: (stringParts collect: [ :part |
			{
				#string_content -> [ :p | self stringContentToZagAST: p sourcePart type: stringType ].
				#interpolation -> [ :p | self interpolationToTemplateZagAST: p ].
			} asDictionary
				at: part tsNodeType
				ifPresent: [ :b | b value: part ]
				ifAbsent: [ self error: 'Unrecognized type for string child' ]
		]) }
]
