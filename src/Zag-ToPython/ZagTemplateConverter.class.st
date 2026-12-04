"
I am the ZagSendConverter for template strings.
"
Class {
	#name : 'ZagTemplateConverter',
	#superclass : 'ZagSendConverter',
	#category : 'Zag-ToPython-Manifest',
	#package : 'Zag-ToPython',
	#tag : 'Manifest'
}

{ #category : 'setting' }
ZagTemplateConverter class >> putRules: aClass [
	"Add all of my conversion rules to aClass using its at:putRule: message."
	"This message will be called once for each subclass of ZagSendConverter on initialization."
	aClass at: #parts: putRule: self new
]

{ #category : 'visiting' }
ZagTemplateConverter >> visit: aSend asVisitor: aVisitor [
	"Converts aSend to Python, outputting the code to aVisitor.  You may call its visiting helpers."
	"This method assumes, and will only be called if, aSend's selector is appropriate for this object."
	aSend target = (ASRef variable: #PythonStringTemplate) ifFalse: [ self notYetImplemented ].
	(aSend args first isKindOf: ASArray)
		ifFalse: [ self error: 'PythonStringTemplate parts: argument must be ASArray.' ].
	self visitTemplateStringStatements: aSend args first statements asVisitor: aVisitor.
]

{ #category : 'visiting' }
ZagTemplateConverter >> visitTemplateStringStatements: statements asVisitor: aVisitor [
	"Output the quotes for a template string, evaluating aBlock for the body."
	| isMultiline |
	isMultiline := statements anySatisfy: [ :each |
		each isASLiteral and: [ each literal includes: Character cr ] ].
	aVisitor resultStream nextPutAll: (isMultiline ifTrue: [ 't"""' ] ifFalse: [ 't"' ]).
	statements do: [ :each | each isASLiteral ifTrue: [
		aVisitor resultStream nextPutAll: each literal.
	] ifFalse: [
		aVisitor resultStream nextPut: ${; nextPutAll: each args second literal; nextPut: $}.
	] ].
	aVisitor resultStream nextPutAll: (isMultiline ifTrue: [ '"""' ] ifFalse: [ '"' ]).
]
