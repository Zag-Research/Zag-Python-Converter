Extension { #name : 'Object' }

{ #category : '*Zag-PythonFeatures' }
Object >> isComplexNumber [
	^false
]

{ #category : '*Zag-PythonFeatures' }
Object >> isMatchVariable [
	^false
]

{ #category : '*Zag-PythonFeatures' }
Object >> isOrdered [
	"Returns true iff I support the comparison operators (<, >, <=, >=).  Non-ordered objects can still implement = and ~=."
	^false
]

{ #category : '*Zag-PythonFeatures' }
Object >> match [
	^Match new: self
]

{ #category : '*Zag-PythonFeatures' }
Object >> match: aBlock [
	^Match on: self match: aBlock
]

{ #category : '*Zag-PythonFeatures' }
Object >> pythonAnd: other [
	"Like 'and:', but using Python's truthy/falsy semantics."
	^self toPythonBoolean
		ifTrue: [ other value ]
		ifFalse: [ self ].
]

{ #category : '*Zag-PythonFeatures' }
Object >> pythonNot [
	"Like 'not', but using Python's truthy semantics."
	^self toPythonBoolean not.
]

{ #category : '*Zag-PythonFeatures' }
Object >> pythonOr: other [
	"Like 'or:', but using Python's truthy/falsy semantics."
	^self toPythonBoolean
		ifTrue: [ self ]
		ifFalse: [ other value ].
]

{ #category : '*Zag-PythonFeatures' }
Object >> toPythonBoolean [
	"Returns me as a boolean according to Python's truthiness semantics."
	"0, nil, false and empty collections are falsy, everything else is truthy."
	^self isNotNil.
]
