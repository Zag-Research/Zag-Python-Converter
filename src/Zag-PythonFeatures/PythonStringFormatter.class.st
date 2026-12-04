"
I am a formatter that can format strings according to Python's format specifications.
"
Class {
	#name : 'PythonStringFormatter',
	#superclass : 'Object',
	#instVars : [
		'conversionType'
	],
	#category : 'Zag-PythonFeatures-Strings',
	#package : 'Zag-PythonFeatures',
	#tag : 'Strings'
}

{ #category : 'instance creation' }
PythonStringFormatter class >> fromString: formatString [
	"Gets an instance of me from a Python format string."
	^self fromString: formatString conversionType: #str
]

{ #category : 'instance creation' }
PythonStringFormatter class >> fromString: formatString conversionType: conversionType [
	"Gets an instance of me from a Python format string."
	self notYetImplemented
]

{ #category : 'formatting' }
PythonStringFormatter class >> fromString: formatString conversionType: conversionType format: anObject [
	"Format a string using a new formatter."
	^(self fromString: formatString conversionType: conversionType) format: anObject
]

{ #category : 'formatting' }
PythonStringFormatter class >> fromString: formatString format: anObject [
	"Formats an object using a new formatter."
	^(self fromString: formatString conversionType: #str) format: anObject
]

{ #category : 'accessing' }
PythonStringFormatter >> conversionType [

	^ conversionType
]

{ #category : 'accessing' }
PythonStringFormatter >> conversionType: aSymbol [
	(#(#str #repr #ascii) includes: aSymbol) ifFalse: [ self error: 'Invalid conversion type' ].
	conversionType := aSymbol
]

{ #category : 'formatting' }
PythonStringFormatter >> format: anObject [
	"Formats the provided object according to my specifications."
	self notYetImplemented
]
