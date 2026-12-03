"
I am the ZagSendConverter for #value and related calls.

My variable #directArguments is true if my send's args array is the function's arguments (e.g. value, value:value), and false otherwise (e.g. valueWithArguments:).
"
Class {
	#name : 'ZagValueCallConverter',
	#superclass : 'ZagSendConverter',
	#instVars : [
		'directArguments'
	],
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
	| direct |
	direct := self new directArguments: true; yourself.
	#(#value #value: #value:value: #value:value:value: #value:value:value:value:) do: [ :selector |
		self at: selector putRule: direct ].
	self at: #valueWithArguments: putRule: (self new directArguments: false; yourself).
]

{ #category : 'accessing' }
ZagValueCallConverter >> argumentsOf: aSend [
	"Accepts a send, and returns an array containing an array of the direct arguments, and the splat (nil if absent)."
	self directArguments ifTrue: [ ^{ aSend args. nil } ].
	(aSend args first isKindOf: ASArray) ifTrue: [ ^{ aSend args first statements. nil} ].
	(aSend args first isASSend and: [ aSend args first selector = #, and: [
		aSend args first target isKindOf: ASArray ] ]) ifTrue: [
			^{ aSend args first target statements. aSend args first args first } ].
	^{ #(). aSend args first }

]

{ #category : 'accessing' }
ZagValueCallConverter >> directArguments [

	^ directArguments
]

{ #category : 'accessing' }
ZagValueCallConverter >> directArguments: anObject [

	directArguments := anObject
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
	| argsAndSplat arguments splat |
	(aVisitor inFunction and: [ self class isReturn: aSend ])
		ifTrue: [ ^self outputReturn: aSend args first asVisitor: aVisitor ].
	argsAndSplat := self argumentsOf: aSend. arguments := argsAndSplat first. splat := argsAndSplat second.
	splat
		ifNil: [ aVisitor outputCall: aSend target variable args: arguments ]
		ifNotNil: [ aVisitor outputCall: aSend target variable args: arguments splat: splat ].
	
]
