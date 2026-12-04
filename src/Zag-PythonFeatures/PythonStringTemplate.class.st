"
I represent a Python t-string.  My parts is a collection of string literals and PythonStringInterpolation instances.
"
Class {
	#name : 'PythonStringTemplate',
	#superclass : 'Object',
	#instVars : [
		'parts'
	],
	#category : 'Zag-PythonFeatures-Strings',
	#package : 'Zag-PythonFeatures',
	#tag : 'Strings'
}

{ #category : 'instance creation' }
PythonStringTemplate class >> parts: parts [
	^self new parts: parts; yourself
]

{ #category : 'accessing' }
PythonStringTemplate >> parts [

	^ parts
]

{ #category : 'accessing' }
PythonStringTemplate >> parts: aCollection [
	aCollection isCollection ifFalse: [ self error: 'parts must be a collection' ].
	(aCollection allSatisfy: [ :each | each isString or: [ each isKindOf: PythonStringInterpolation ] ])
		ifFalse: [ self error: 'Members must be strings or interpolations' ].
	parts := aCollection
]
