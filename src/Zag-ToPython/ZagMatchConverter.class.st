"
I am the ZagSendConverter for stuff that converts to a match statement.
"
Class {
	#name : 'ZagMatchConverter',
	#superclass : 'ZagSendConverter',
	#instVars : [
		'targetPosition',
		'blockPosition'
	],
	#category : 'Zag-ToPython-Converter',
	#package : 'Zag-ToPython',
	#tag : 'Converter'
}

{ #category : 'setting' }
ZagMatchConverter class >> putRules: aClass [
	"Add all of my conversion rules to aClass using its at:putRule: message."
	"This message will be called once for each subclass of ZagSendConverter on initialization."
	aClass at: #on:match: putRule: (self new targetPosition: 1; blockPosition: 2; yourself).
	aClass at: #match: putRule: (self new targetPosition: 0; blockPosition: 1; yourself).
]

{ #category : 'accessing' }
ZagMatchConverter >> blockPosition [

	^ blockPosition
]

{ #category : 'accessing' }
ZagMatchConverter >> blockPosition: anObject [

	blockPosition := anObject
]

{ #category : 'accessing' }
ZagMatchConverter >> targetPosition [

	^ targetPosition
]

{ #category : 'accessing' }
ZagMatchConverter >> targetPosition: anObject [

	targetPosition := anObject
]

{ #category : 'visiting' }
ZagMatchConverter >> visit: aSend asVisitor: aVisitor [
	"Converts aSend to Python, outputting the code to aVisitor.  You may call its visiting helpers."
	"This method assumes, and will only be called if, aSend's selector is appropriate for this object."
	| target block |
	target := self targetPosition isZero ifTrue: [ aSend target ] ifFalse: [ aSend args at: self targetPosition ].
	block := self blockPosition isZero ifTrue: [ aSend target ] ifFalse: [ aSend args at: self blockPosition ].
	block isASBlock ifTrue: [ block := block body first ].
	aVisitor resultStream nextPutAll: 'match '.
	aVisitor visit: target.
	aVisitor resultStream nextPut: $:; nextPut: Character cr.
	aVisitor visitIndentedBlock: block sends.
]
