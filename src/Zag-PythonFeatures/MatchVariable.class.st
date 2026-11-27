"
I represent a variable reference in a match literal.  When comparing to me, I am considered equal to anything, and the matcher remembers what I was equaled to.
"
Class {
	#name : 'MatchVariable',
	#superclass : 'Object',
	#instVars : [
		'variable'
	],
	#category : 'Zag-PythonFeatures-Control Flow',
	#package : 'Zag-PythonFeatures',
	#tag : 'Control Flow'
}

{ #category : 'accessing' }
MatchVariable class >> variable: aSymbol [
	aSymbol isSymbol ifFalse: [ self error: 'Variable names must be symbols.' ].
	^self new variable: aSymbol; yourself.
]

{ #category : 'testing' }
MatchVariable >> isMatchVariable [
	^true
]

{ #category : 'accessing' }
MatchVariable >> variable [

	^ variable
]

{ #category : 'accessing' }
MatchVariable >> variable: anObject [

	variable := anObject
]
