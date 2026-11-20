"
I represent a match statement, which takes an object and matches it to one of any number of conditions.

My variables are:
- #objectToMatch, which represents the object that matches to case conditions,
- #matchState, which is #ready if the next run: statement would match, #missed if the next run: statement woul not match, and #done if a run: block has already successfully executed from a valid match.
- #returnValue, which is the return value of the valid match's block, and is returned by all run: calls.
- #returnBlock, an optional block that, if not nil, is passed the successful match's return value.  Used for returning early.

Check the documentation of the methods in the controlling protocol to see what conditions a match can have.  If there are multiple conditions before a run:, it only matches if all of them are true.  If there are no conditions before a run:, it always matches.
"
Class {
	#name : 'Match',
	#superclass : 'Object',
	#instVars : [
		'objectToMatch',
		'matchState',
		'returnValue',
		'returnBlock'
	],
	#category : 'Zag-PythonFeatures-Control Flow',
	#package : 'Zag-PythonFeatures',
	#tag : 'Control Flow'
}

{ #category : 'instance creation' }
Match class >> new [
	^self new: true
]

{ #category : 'instance creation' }
Match class >> new: anObject [
	| matcher |
	matcher := self basicNew.
	matcher initialize.
	matcher objectToMatch: anObject.
	^matcher.
]

{ #category : 'execution' }
Match class >> on: anObject match: aBlock [
	"Run a match in a block.  Its argument is a matcher that can be used as normal.  The block immediately exits after a match is found."
	| matcher |
	matcher := self basicNew.
	matcher initialize.
	matcher objectToMatch: anObject.
	matcher returnBlock: [ :x | ^x ].
	aBlock cull: matcher.
	^nil.
]

{ #category : 'controlling' }
Match >> case: anObject [
	"This condition matches if my object to match is equal to the argument."
	^self guard: [ self objectToMatch = anObject ]
]

{ #category : 'helpers' }
Match >> case: anObject guard: aCondition run: aBlock [
	matchState = #ready ifFalse: [ ^returnValue ].
	(self objectToMatch = anObject and: [ aCondition value ]) ifTrue: [
		returnValue := aBlock value.
		matchState := #done.
		returnBlock ifNotNil: [ ^returnBlock value: returnValue ].
	].
	^returnValue
	
]

{ #category : 'helpers' }
Match >> case: anObject run: aBlock [
	matchState = #ready ifFalse: [ ^returnValue ].
	self objectToMatch = anObject ifTrue: [
		returnValue := aBlock value.
		matchState := #done.
		returnBlock ifNotNil: [ ^returnBlock value: returnValue ].
	].
	^returnValue
	
]

{ #category : 'controlling' }
Match >> cases: aCollection [
	"This condition matches if my object to match is any of the elements of the provided collection."
	^self guard: [ aCollection includes: self objectToMatch ]
]

{ #category : 'helpers' }
Match >> cases: aCollection guard: aCondition run: aBlock [
	matchState = #ready ifFalse: [ ^returnValue ].
	((aCollection includes: self objectToMatch) and: [ aCondition value ]) ifTrue: [
		returnValue := aBlock value.
		matchState := #done.
		returnBlock ifNotNil: [ ^returnBlock value: returnValue ].
	].
	^returnValue
	
]

{ #category : 'helpers' }
Match >> cases: aCollection run: aBlock [
	matchState = #ready ifFalse: [ ^returnValue ].
	(aCollection includes: self objectToMatch) ifTrue: [
		returnValue := aBlock value.
		matchState := #done.
		returnBlock ifNotNil: [ ^returnBlock value: returnValue ].
	].
	^returnValue
	
]

{ #category : 'controlling' }
Match >> guard: aCondition [
	"This condition matches if the provided boolean (or block) is true."
	(matchState = #ready and: [ aCondition value not ])
		ifTrue: [ matchState := #missed ].
	^returnValue
]

{ #category : 'helpers' }
Match >> guard: aCondition run: aBlock [
	matchState = #ready ifFalse: [ ^returnValue ].
	aCondition value ifTrue: [
		returnValue := aBlock value.
		matchState := #done.
		returnBlock ifNotNil: [ ^returnBlock value: returnValue ].
	].
	^returnValue
	
]

{ #category : 'initialization' }
Match >> initialize [
	super initialize.
	matchState := #ready.
]

{ #category : 'accessing' }
Match >> objectToMatch [

	^ objectToMatch
]

{ #category : 'accessing' }
Match >> objectToMatch: anObject [

	objectToMatch := anObject
]

{ #category : 'accessing' }
Match >> returnBlock [

	^ returnBlock
]

{ #category : 'accessing' }
Match >> returnBlock: anObject [

	returnBlock := anObject
]

{ #category : 'evaluating' }
Match >> run: aBlock [
	matchState = #ready ifTrue: [ 
		returnValue := aBlock value.
		matchState := #done.
		returnBlock ifNotNil: [ ^returnBlock value: returnValue ].
	].
	matchState = #missed ifTrue: [ matchState := #ready ].
	^returnValue.
]
