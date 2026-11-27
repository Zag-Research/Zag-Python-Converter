"
I represent a match statement, which takes an object and matches it to one of any number of conditions.

My variables are:
- #objectToMatch, which represents the object that matches to case conditions,
- #matchState, which is #ready if the next run: statement would match, #missed if the next run: statement woul not match, and #done if a run: block has already successfully executed from a valid match.
- #matchedValues, a dictionary of all values that have been matched by MatchVariable instances.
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
		'matchedValues',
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
	^self guard: [ self matchingEqual: anObject to: self objectToMatch ]
]

{ #category : 'helpers' }
Match >> case: anObject guard: aCondition run: aBlock [
	matchState = #ready ifFalse: [ ^returnValue ].
	((self matchingEqual: anObject to: self objectToMatch) and: [ aCondition value ]) ifTrue: [
		returnValue := aBlock valueWithArguments: self runArguments.
		matchState := #done.
		matchedValues := Dictionary new.
		returnBlock ifNotNil: [ ^returnBlock value: returnValue ].
	].
	matchedValues := Dictionary new.
	^returnValue
	
]

{ #category : 'helpers' }
Match >> case: anObject run: aBlock [
	matchState = #ready ifFalse: [ ^returnValue ].
	(self matchingEqual: anObject to: self objectToMatch) ifTrue: [
		returnValue := aBlock valueWithArguments: self runArguments.
		matchState := #done.
		matchedValues := Dictionary new.
		returnBlock ifNotNil: [ ^returnBlock value: returnValue ].
	].
	matchedValues := Dictionary new.
	^returnValue
	
]

{ #category : 'controlling' }
Match >> cases: aCollection [
	"This condition matches if my object to match is any of the elements of the provided collection."
	^self guard: [ aCollection anySatisfy: [ :each | self matchingEqual: each to: self objectToMatch ] ]
]

{ #category : 'helpers' }
Match >> cases: aCollection guard: aCondition run: aBlock [
	matchState = #ready ifFalse: [ ^returnValue ].
	((aCollection anySatisfy: [ :each | self matchingEqual: each to: self objectToMatch ])
			and: [ aCondition value ]) ifTrue: [
		returnValue := aBlock valueWithArguments: self runArguments.
		matchState := #done.
		matchedValues := Dictionary new.
		returnBlock ifNotNil: [ ^returnBlock value: returnValue ].
	].
	matchedValues := Dictionary new.
	^returnValue
	
]

{ #category : 'helpers' }
Match >> cases: aCollection run: aBlock [
	matchState = #ready ifFalse: [ ^returnValue ].
	(aCollection anySatisfy: [ :each | self matchingEqual: each to: self objectToMatch ]) ifTrue: [
		returnValue := aBlock valueWithArguments: self runArguments.
		matchState := #done.
		matchedValues := Dictionary new.
		returnBlock ifNotNil: [ ^returnBlock value: returnValue ].
	].
	matchedValues := Dictionary new.
	^returnValue
	
]

{ #category : 'matching' }
Match >> collectionMatchingEqual: collection1 to: collection2 [
	collection1 isCollection ifFalse: [ ^false ].
	collection1 size = collection2 size ifFalse: [ ^false ].
	1 to: collection1 size do: [ :i |
		(self matchingEqual: (collection1 at: i) to: (collection2 at: i)) ifFalse: [ ^false ]
	].
	^true.
]

{ #category : 'matching' }
Match >> dictionaryMatchingEqual: dict1 to: dict2 [
	dict2 isDictionary ifFalse: [ ^false ].
	dict1 keys = dict2 keys ifFalse: [ ^false ].
	dict1 keysDo: [ :k | (self matchingEqual: (dict1 at: k) to: (dict2 at: k)) ifFalse: [ ^false ] ].
	^true.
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
		returnValue := aBlock valueWithArguments: self runArguments.
		matchState := #done.
		matchedValues := Dictionary new.
		returnBlock ifNotNil: [ ^returnBlock value: returnValue ].
	].
	matchedValues := Dictionary new.
	^returnValue
	
]

{ #category : 'initialization' }
Match >> initialize [
	super initialize.
	matchState := #ready.
	matchedValues := Dictionary new.
]

{ #category : 'accessing' }
Match >> matchedValues [

	^ matchedValues
]

{ #category : 'matching' }
Match >> matchingEqual: obj1 to: obj2 [
	"Tells whether two objects are equal, but under special matching rules:"
	"- All collections are equal if they have the same contents."
	"- MatchVariable instances are equal to anything, and the value they matched is passed as an argument to the run: block, in alphabetical name order."
	obj1 isMatchVariable ifTrue: [
		matchedValues at: obj1 variable put: obj2.
		^true.
	].
	obj1 isDictionary ifTrue: [ ^self dictionaryMatchingEqual: obj1 to: obj2 ].
	(obj1 isCollection and: [ obj1 isSequenceable ]) ifTrue: [ ^self collectionMatchingEqual: obj1 to: obj2 ].
	^obj1 = obj2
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
		returnValue := aBlock valueWithArguments: self runArguments.
		matchState := #done.
		matchedValues := Dictionary new.
		returnBlock ifNotNil: [ ^returnBlock value: returnValue ].
	].
	matchState = #missed ifTrue: [ matchState := #ready ].
	matchedValues := Dictionary new.
	^returnValue.
]

{ #category : 'helpers' }
Match >> runArguments [
	"Get the list of arguments passed to a run: block."
	^matchedValues keysSortedSafely collect: [ :k | matchedValues at: k ].
]
