"
I am a visitor that can be used to convert Zag ASTs into Python source code.
"
Class {
	#name : 'ZagToPythonVisitor',
	#superclass : 'Object',
	#instVars : [
		'resultStream',
		'indentLevel',
		'nestingLevel',
		'inFunction'
	],
	#category : 'Zag-ToPython-Converter',
	#package : 'Zag-ToPython',
	#tag : 'Converter'
}

{ #category : 'converting' }
ZagToPythonVisitor class >> astToPythonSource: anAST [
	"Convert a Zag AST to Python source code."
	^String streamContents: [ :stream | self new resultStream: stream; visit: anAST ]
]

{ #category : 'transformations' }
ZagToPythonVisitor class >> demangle: aName forClass: aClassName [
	| aNameString aClassNameString isUnderscore |
	isUnderscore := [ :char | char = $_ ].
	aNameString := aName asString.
	aClassNameString := aClassName asString.
	(aClassNameString allSatisfy: isUnderscore) ifTrue: [ ^aName ].
	aClassNameString := aClassNameString trimLeft: isUnderscore.
	^(aNameString allButFirst: aClassNameString size + 1) asSymbol.
]

{ #category : 'testing' }
ZagToPythonVisitor class >> isFunction: aBlock [
	aBlock isASBlock ifFalse: [ ^false ].
	aBlock body size < 1 ifTrue: [ ^false ].
	aBlock body first isASSend ifFalse: [ ^false ].
	^aBlock body first selector = #valueWithReturn.
]

{ #category : 'testing' }
ZagToPythonVisitor class >> isPrint: aCascade [
	"Tests if an ASCascade should be translated to a print statement."
	| targetMatches twoSends firstMatches secondMatches |
	targetMatches := aCascade target = (ASRef variable: #Transcript).
	twoSends := aCascade sends size = 2.
	firstMatches := aCascade sends first selector = #show:.
	secondMatches := aCascade sends last selector = #cr.
	^targetMatches & twoSends & firstMatches & secondMatches.
]

{ #category : 'constants' }
ZagToPythonVisitor class >> mainMethodSelector [
	"The selector used for the main method, where non-method code is put in."
	^#main.
]

{ #category : 'instance creation' }
ZagToPythonVisitor class >> new [
	^self basicNew indentLevel: 0; nestingLevel: 0; inFunction: false; yourself.
]

{ #category : 'constants' }
ZagToPythonVisitor class >> pythonReservedKeywords [
	"Returns a set of all names that are reserved keywords in Python, as symbols."
	"Note that soft keywords (match/case/_ in match statements; type in type statements) are not in this list, as they need to be specially handled by their statements."
	^#(
		#False #None #True #and #as #assert async
		#await #break #class #continue #def #del #elif
		#else #except #finally #for #from #global #if
		#import #in #is #lambda #nonlocal #not #or
		#pass #raise #return #try #while #with #yield
	) asSet
]

{ #category : 'testing' }
ZagToPythonVisitor class >> shouldBeDemangled: aName forClass: aClassName [
	| aNameString aClassNameString |
	aNameString := aName asString.
	aClassNameString := aClassName asString.
	aClassNameString := aClassNameString trimLeft: [ :c | c = $_ ].
	(aNameString includesSubstring: aClassNameString) ifFalse: [ ^false ].
	^aNameString first = $_. 
]

{ #category : 'constants' }
ZagToPythonVisitor class >> specialLiterals [
	"The literals that have different names in Python from their Smalltalk string representation."
	^{
		nil -> 'None'.
		true -> 'True'.
		false -> 'False'.
		Exception -> 'BaseException'.
		Error -> 'Exception'.
	} asDictionary
]

{ #category : 'setting' }
ZagToPythonVisitor >> addIndent: anInteger [
	"Changes my indent level by the amount provided."
	"The argument can be a negative integer to reduce indent."
	indentLevel := indentLevel + anInteger.
]

{ #category : 'setting' }
ZagToPythonVisitor >> addNesting: anInteger [
	"Changes my nesting level by the amount provided."
	"The argument can be a negative integer to reduce nesting."
	nestingLevel := nestingLevel + anInteger.
]

{ #category : 'accessing' }
ZagToPythonVisitor >> inFunction [
	"Returns true if I am in a function."
	^ inFunction
]

{ #category : 'accessing' }
ZagToPythonVisitor >> inFunction: anObject [

	inFunction := anObject
]

{ #category : 'testing' }
ZagToPythonVisitor >> inSubexpression [
	"Returns true iff I am currently visiting a subexpression, like the bracketed part of a := (b := c)."
	^self nestingLevel > 1
]

{ #category : 'accessing' }
ZagToPythonVisitor >> indentLevel [
	"The current indent level for my outputted Python code."
	"A non-negative integer referring to the number of tab characters I will output before each line."
	^indentLevel
]

{ #category : 'setting' }
ZagToPythonVisitor >> indentLevel: anInteger [
	"Sets my current indent level."
	indentLevel := anInteger.
]

{ #category : 'accessing' }
ZagToPythonVisitor >> nestingLevel [
	"The current nesting level for my outputted Python code."
	^nestingLevel
]

{ #category : 'setting' }
ZagToPythonVisitor >> nestingLevel: anInteger [
	"Sets my current nesting level."
	nestingLevel := anInteger.
]

{ #category : 'printing helpers' }
ZagToPythonVisitor >> outputCall: selector args: args [
	"Prints a function call to my stream."
	self resultStream nextPutAll: selector asString.
	self outputCollection: args begin: '(' end: ')' separator: ', '.
]

{ #category : 'printing helpers' }
ZagToPythonVisitor >> outputCall: selector args: args splat: splat [
	"Prints a function call with a splat at the end to my stream."
	self resultStream nextPutAll: selector asString; nextPut: $(.
	args do: [ :arg | self visit: arg. self resultStream nextPutAll: ', ' ].
	self resultStream nextPut: $*.
	self visit: splat.
	self resultStream nextPut: $).
	
]

{ #category : 'printing helpers' }
ZagToPythonVisitor >> outputCollection: aCollection begin: startDelimiter end: endDelimiter separator: separator [
	"Output a collection to the standard output.  The start, end and separator can be customized.  All should be strings."
	self resultStream nextPutAll: startDelimiter.
	aCollection
		do: [ :each | self visit: each ]
		separatedBy: [ self resultStream nextPutAll: separator ].
	self resultStream nextPutAll: endDelimiter.
]

{ #category : 'printing helpers' }
ZagToPythonVisitor >> printStringLiteral: aString [
	"Prints a Python string literal, including the proper quotes"
	| multiline |
	multiline := aString includes: Character cr.
	self resultStream nextPutAll: (multiline ifTrue: [ '"""' ] ifFalse: [ '"' ]).
	self resultStream nextPutAll: aString.
	self resultStream nextPutAll: (multiline ifTrue: [ '"""' ] ifFalse: [ '"' ]).
]

{ #category : 'accessing' }
ZagToPythonVisitor >> resultStream [
	"Gets my result stream."
	^resultStream
]

{ #category : 'setting' }
ZagToPythonVisitor >> resultStream: aStream [
	"Sets my result stream."
	resultStream := aStream
]

{ #category : 'visiting' }
ZagToPythonVisitor >> visit: anAST [
	"Accepts an AST, and prints its corresponding Python source to my result stream."
	| returnValue |
	self addNesting: 1.
	returnValue := anAST accept: self.
	self addNesting: -1.
	^returnValue.
]

{ #category : 'printing helpers' }
ZagToPythonVisitor >> visit: anObject withBrackets: enableBrackets [
	"Prints an object, maybe with brackets around it."
	enableBrackets ifTrue: [ resultStream nextPut: $( ].
	self visit: anObject.
	enableBrackets ifTrue: [ resultStream nextPut: $) ].
]

{ #category : 'visiting' }
ZagToPythonVisitor >> visitArray: anArray [
	self outputCollection: anArray statements begin: '[' end: ']' separator: ', '
]

{ #category : 'visiting' }
ZagToPythonVisitor >> visitAssign: anAssign [
	"Visits an ASAssign, adding its associated Python source to my stream."
	(self class isFunction: anAssign expression) ifTrue: [
		self resultStream nextPutAll: 'def '.
		self outputCall: anAssign variable variable args: anAssign expression arguments.
		self resultStream nextPut: $:; nextPut: Character cr.
		self visitFunctionBlock: anAssign expression body first target.
	] ifFalse: [
		self visit: anAssign variable.
		self resultStream nextPutAll: (self nestingLevel > 1 ifTrue: [' := '] ifFalse: [' = ']).
		self visit: anAssign expression withBrackets: anAssign expression isASAssign.
	]
]

{ #category : 'visiting' }
ZagToPythonVisitor >> visitCascade: aCascade [
	"Visits an ASCascade, adding its associated Python source to my stream."
	(self class isPrint: aCascade) ifTrue: [ ^self outputCall: #print args: { aCascade sends first args first } ].
	aCascade sends collect: [ :send | send target: aCascade target ] thenDo: [ :each | self visit: each ]
]

{ #category : 'visiting' }
ZagToPythonVisitor >> visitComment: aComment [
	self resultStream nextPutAll: '# '.
	self resultStream nextPutAll: aComment text.
]

{ #category : 'printing helpers' }
ZagToPythonVisitor >> visitFunctionBlock: aBlock [
	"Output the provided block as an indented Python block."
	| previouslyInFunction |
	previouslyInFunction := self inFunction.
	self
		inFunction: true; addIndent: 1;
		visitStatements: aBlock;
		addIndent: -1; inFunction: previouslyInFunction.
]

{ #category : 'printing helpers' }
ZagToPythonVisitor >> visitIndentedBlock: aBlock [
	"Output the provided block as an indented Python block."
	self addIndent: 1; visitStatements: aBlock; addIndent: -1
]

{ #category : 'visiting' }
ZagToPythonVisitor >> visitLiteral: aLiteral [
	"Visits an ASLiteral, adding its associated Python source to my stream."
	aLiteral literal isString ifTrue: [ ^self printStringLiteral: aLiteral literal ].
	aLiteral literal isCollection ifTrue: [ | literals |
		literals := aLiteral literal collect: [ :each | ASLiteral literal: each ].
		^self visitArray: (ASArray statements: literals)
	].
	self class specialLiterals
		at: aLiteral literal
		ifPresent: [ :asString | ^self resultStream nextPutAll: asString ].
	self resultStream nextPutAll: aLiteral literal asString.
]

{ #category : 'visiting' }
ZagToPythonVisitor >> visitMethod: aMethod [
	"Outputs a method to the result."
	aMethod selector = self class mainMethodSelector ifTrue: [
		^self visitStatements: aMethod
	].
	self shouldBeImplemented.

]

{ #category : 'visiting' }
ZagToPythonVisitor >> visitRef: aRef [
	"Visits an ASRef, adding its associated Python source to my stream."
	self resultStream nextPutAll: aRef variable asString.
	(self class pythonReservedKeywords includes: aRef variable)
		ifTrue: [ self resultStream nextPut: $_ ].
]

{ #category : 'visiting' }
ZagToPythonVisitor >> visitReturn: aReturn [
	"Visits an ASReturn, adding its associated Python source to my stream."
	resultStream nextPutAll: 'return '.
	self visit: aReturn expression.
]

{ #category : 'visiting' }
ZagToPythonVisitor >> visitSend: aSend [
	"Prints a send operation to my stream."
	ZagSendConverter visit: aSend asVisitor: self
]

{ #category : 'printing helpers' }
ZagToPythonVisitor >> visitStatements: aCollectionOrNil [
	"Outputs the statements in aCollection, calling their accept: method."
	"The argument can be nil or empty, in which case 'pass' will be outputted."
	"The argument can also be a method/block node, in which its body will be visited."
	| oldNestingLevel |
	oldNestingLevel := self nestingLevel.
	self nestingLevel: 0.
	aCollectionOrNil
		ifNil: [ self withIndentAndNewline: [ self resultStream nextPutAll: 'pass' ] ]
		ifNotNil: [ | statements |
			statements := (aCollectionOrNil respondsTo: #body)
				ifTrue: [ aCollectionOrNil body ]
				ifFalse: [ aCollectionOrNil ].
			statements
				ifEmpty: [ self withIndentAndNewline: [ self resultStream nextPutAll: 'pass' ] ]
				ifNotEmpty: [ statements do: [ :each |
					self withIndentAndNewline: [ self visit: each ] ].
		] ].
	self nestingLevel: oldNestingLevel.
]

{ #category : 'printing helpers' }
ZagToPythonVisitor >> withIndentAndNewline: aBlock [
	"Indents, then runs aBlock, then outputs a newline."
	self indentLevel timesRepeat: [
			resultStream nextPut: Character tab.
	].
	aBlock value.
	resultStream nextPut: Character cr.
]
