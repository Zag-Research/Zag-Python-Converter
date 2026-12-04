"
I am the ZagSendConverter for binary operations.

My `#pythonSelector` variable contains the selector that will be used in Python.
"
Class {
	#name : 'ZagBinaryOperatorConverter',
	#superclass : 'ZagOperatorConverter',
	#category : 'Zag-ToPython-Converter',
	#package : 'Zag-ToPython',
	#tag : 'Converter'
}

{ #category : 'constants' }
ZagBinaryOperatorConverter class >> argumentCount [
	^1
]

{ #category : 'formatting' }
ZagBinaryOperatorConverter class >> formatStringComponents: aSend [
	"If aSend can be converted to a format string, return the parts.  Otherwise, return nil."

	| parts |
	parts := self monoidParts: aSend forOperator: #,.
	^(parts allSatisfy: [ :part | self isValidFormatPart: part ])
		  ifTrue: [ parts ] ifFalse: [ nil ]
]

{ #category : 'testing' }
ZagBinaryOperatorConverter class >> isValidFormatPart: part [
	"Returns true iff part is a valid part of a format string."
	part isASLiteral ifTrue: [ ^part literal isString ].
	part isASSend ifTrue: [
		^#(#asString #fromString:format: fromString:conversionType:format:) includes: part selector ].
	^false.
]

{ #category : 'converting' }
ZagBinaryOperatorConverter class >> monoidParts: aSend forOperator: aSelector [
	"Converts the parts of a monoid operator to a list."
	| leftParts rightParts |
	(aSend isASSend and: [ aSend selector = aSelector ]) ifFalse: [ ^{ aSend } ].
	leftParts := self monoidParts: aSend target forOperator: aSelector.
	rightParts := self monoidParts: aSend args first forOperator: aSelector.
	^leftParts,rightParts.
]

{ #category : 'constants' }
ZagBinaryOperatorConverter class >> precedenceMap [
	"A dictionary mapping binary Python operators to their precedence."
	"source: https://www.w3schools.com/python/python_operators_precedence.asp"
	^{
		#** -> 11.
		#* -> 9. #/ -> 9. #// -> 9. #% -> 9.
		#+ -> 8. #- -> 8.
		#<< -> 7. #>> -> 7.
		#& -> 6.
		#'^' -> 5.
		#| -> 4.
		#== -> 3. #!= -> 3. #> -> 3. #>= -> 3. #< -> 3. #<= -> 3.
		#is -> 3. #'is not' -> 3. #in -> 3. #'not in' -> 3.
		#and -> 1.
		#or -> 0.
	} asDictionary.
]

{ #category : 'setting' }
ZagBinaryOperatorConverter class >> putRules: aClass [
	self selectorMap keysAndValuesDo: [ :stSelector :pySelector |
		aClass at: stSelector putRule: (self new pythonSelector: pySelector)
	]
]

{ #category : 'constants' }
ZagBinaryOperatorConverter class >> selectorMap [
	"Returns a dictionary mapping Smalltalk operands to Python."
	^{ 
		#+ -> #+.
		#+, -> #+.
		#, -> #+.
		#- -> #-.
		#* -> #*.
		#/ -> #/.
		#// -> #//.
		#% -> #%.
		#& -> #&.
		#| -> #|.
		#< -> #<.
		#<= -> #<=.
		#> -> #>.
		#>= -> #>=.
		#raisedTo: -> #**.
		#bitXor: -> #'^'.
		#bitShift: -> #<<.
		#= -> #==.
		#~= -> #!=.
		#== -> #is.
		#~~ -> #'is not'.
		#and: -> #and.
		#pythonAnd: -> #and.
		#or: -> #or.
		#pythonOr: -> #or.
	} asDictionary.
]

{ #category : 'visiting' }
ZagBinaryOperatorConverter class >> visitFormatParts: parts asVisitor: aVisitor [
	"Output a format string to the provided visitor, given its parts."
	| isMultiline |
	isMultiline := parts anySatisfy: [ :each | each isASLiteral and: [ each literal includes: Character cr ] ].
	aVisitor resultStream nextPutAll: (isMultiline ifTrue: [ 'f"""' ] ifFalse: [ 'f"' ]).
	parts do: [ :each | each isASLiteral ifTrue: [
		aVisitor resultStream nextPutAll: each literal.
	] ifFalse: [
		aVisitor resultStream nextPut: ${.
		self visitFormatSend: each asVisitor: aVisitor.
		aVisitor resultStream nextPut: $}.
	]].
	aVisitor resultStream nextPutAll: (isMultiline ifTrue: [ '"""' ] ifFalse: [ '"' ]).
]

{ #category : 'visiting' }
ZagBinaryOperatorConverter class >> visitFormatSend: aSend asVisitor: aVisitor [
	| expression conversion formatString |
	expression := nil. conversion := nil. formatString := nil.
	expression := aSend selector = #asString ifTrue: [ aSend target ] ifFalse: [ aSend args last ].
	aSend selector = #fromString:format: ifTrue: [ formatString := aSend args first literal ].
	aSend selector = #fromString:conversionType:format: ifTrue: [
		formatString := aSend args first literal.
		conversion := aSend args second literal ].
	aVisitor visit: expression.
	conversion ifNotNil: [ aVisitor resultStream nextPut: $!; nextPut: conversion asString first ].
	formatString ifNotNil: [ aVisitor resultStream nextPut: $:; nextPutAll: formatString ].
]

{ #category : 'visiting' }
ZagBinaryOperatorConverter >> visit: aSend asVisitor: aVisitor [
	"Converts aSend to Python, outputting the code to aVisitor.  You may call its visiting helpers."
	"This method assumes, and will only be called if, aSend's selector is appropriate for this object."
	| arg |
	(self class formatStringComponents: aSend)
		ifNotNil: [ :parts | ^self class visitFormatParts: parts asVisitor: aVisitor ].
	aVisitor visit: aSend target withBrackets: (
		self class needsBrackets: aSend forChild: aSend target isTarget: true).
	aVisitor resultStream nextPut: Character space.
	aVisitor resultStream nextPutAll: self pythonSelector.
	aVisitor resultStream nextPut: Character space.
	arg := aSend args first isASBlock
		ifTrue: [ aSend args first body last ]
		ifFalse: [ aSend args first ].
	aVisitor visit: arg withBrackets: (
		self class needsBrackets: aSend forChild: arg isTarget: false).
]
