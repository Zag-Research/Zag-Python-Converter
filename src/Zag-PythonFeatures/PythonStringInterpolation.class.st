"
I represent an interpolation in a t-string.
"
Class {
	#name : 'PythonStringInterpolation',
	#superclass : 'Object',
	#instVars : [
		'interpolationValue',
		'expression',
		'conversion',
		'formatSpec'
	],
	#category : 'Zag-PythonFeatures-Strings',
	#package : 'Zag-PythonFeatures',
	#tag : 'Strings'
}

{ #category : 'constants' }
PythonStringInterpolation class >> fStringConversions [
	"The possible conversion types for format strings."
	^{ 's' -> #str. 'r' -> #repr. 'a' -> #ascii } asDictionary
]

{ #category : 'instance creation' }
PythonStringInterpolation class >> value: anObject sourcePart: aString [
	| remaining formatSpec conversion |
	remaining := aString.
	(remaining includes: $:) ifFalse: [ formatSpec := '' ] ifTrue: [ | parts |
		parts := aString splitOn: ':'. formatSpec := parts second. remaining := parts first.
	].
	(remaining includes: $!) ifFalse: [ conversion := nil ] ifTrue: [ | parts |
		parts := aString splitOn: '!'.
		conversion := self fStringConversions at: parts second ifAbsent: [ self error ].
		remaining := parts first.
	].
	^self new interpolationValue: anObject; expression: remaining; conversion: conversion; formatSpec: formatSpec; yourself.
]

{ #category : 'accessing' }
PythonStringInterpolation >> conversion [

	^ conversion
]

{ #category : 'accessing' }
PythonStringInterpolation >> conversion: aSymbol [
	(#(#str #repr #ascii) includes: aSymbol) ifFalse: [ self error: 'Invalid conversion type' ].
	conversion := aSymbol
]

{ #category : 'accessing' }
PythonStringInterpolation >> expression [

	^ expression
]

{ #category : 'accessing' }
PythonStringInterpolation >> expression: aString [

	expression := aString
]

{ #category : 'accessing' }
PythonStringInterpolation >> formatSpec [

	^ formatSpec
]

{ #category : 'accessing' }
PythonStringInterpolation >> formatSpec: anObject [

	formatSpec := anObject
]

{ #category : 'accessing' }
PythonStringInterpolation >> interpolationValue [

	^ interpolationValue
]

{ #category : 'accessing' }
PythonStringInterpolation >> interpolationValue: anObject [

	interpolationValue := anObject
]
