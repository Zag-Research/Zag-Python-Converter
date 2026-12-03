"
I am the ZagSendConverter for #value and related calls.
"
Class {
	#name : 'ZagValueCallConverter',
	#superclass : 'ZagSendConverter',
	#category : 'Zag-ToPython-Converter',
	#package : 'Zag-ToPython',
	#tag : 'Converter'
}

{ #category : 'testing' }
ZagValueCallConverter class >> isReturn: aSend [
	^aSend selector = #value: and: [ aSend target = (ASRef variable: #return) ]
]

{ #category : 'setting' }
ZagValueCallConverter class >> putRules: aClass [
	"Add all of my conversion rules to aClass using its at:putRule: message."
	"This message will be called once for each subclass of ZagSendConverter on initialization."
	aClass at: #value: putRule: self new
]

{ #category : 'visiting' }
ZagValueCallConverter >> outputReturn: returnValue asVisitor: aVisitor [
	aVisitor resultStream nextPutAll: 'return '.
	aVisitor visit: returnValue.
]

{ #category : 'visiting' }
ZagValueCallConverter >> visit: aSend asVisitor: aVisitor [
	"Converts aSend to Python, outputting the code to aVisitor.  You may call its visiting helpers."
	"This method assumes, and will only be called if, aSend's selector is appropriate for this object."
	(aVisitor inFunction and: [ self class isReturn: aSend ])
		ifTrue: [ ^self outputReturn: aSend args first asVisitor: aVisitor ].
	self notYetImplemented.
]
