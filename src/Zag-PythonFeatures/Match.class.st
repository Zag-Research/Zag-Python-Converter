Class {
	#name : 'Match',
	#superclass : 'Object',
	#instVars : [
		'objectToMatch',
		'matchState',
		'returnValue'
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

{ #category : 'controlling' }
Match >> case: anObject [
	matchState = #matchFinalized ifTrue: [ ^returnValue ].
	(matchState = #noMatch and: [ self objectToMatch = anObject ])
		ifTrue: [ matchState := #matchFound ].
	^returnValue
]

{ #category : 'controlling' }
Match >> cases: aCollection [
	matchState = #matchFinalized ifTrue: [ ^returnValue ].
	(matchState = #noMatch and: [ aCollection includes: self objectToMatch ])
		ifTrue: [ matchState := #matchFound ].
	^returnValue
]

{ #category : 'controlling' }
Match >> guard: aCondition [
	matchState = #matchFinalized ifTrue: [ ^returnValue ].
	(matchState = #matchFound and: [ aCondition value not ])
		ifTrue: [ matchState := #noMatch ].
	^returnValue
]

{ #category : 'initialization' }
Match >> initialize [
	super initialize.
	matchState := #noMatch.
]

{ #category : 'accessing' }
Match >> objectToMatch [

	^ objectToMatch
]

{ #category : 'accessing' }
Match >> objectToMatch: anObject [

	objectToMatch := anObject
]

{ #category : 'evaluating' }
Match >> run: aBlock [
	matchState = #matchFound ifTrue: [ 
		matchState := #matchFinalized.
		returnValue := aBlock value.
	].
	^returnValue
]
