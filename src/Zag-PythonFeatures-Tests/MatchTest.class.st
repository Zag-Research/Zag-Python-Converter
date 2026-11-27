Class {
	#name : 'MatchTest',
	#superclass : 'TestCase',
	#category : 'Zag-PythonFeatures-Tests-Control Flow',
	#package : 'Zag-PythonFeatures-Tests',
	#tag : 'Control Flow'
}

{ #category : 'helpers' }
MatchTest >> matchFactorial: aNumber [
	^aNumber match: [ :matcher | matcher
		case: 0 run: [ 1 ];
		case: #n matchVariable guard: [ aNumber isInteger and: [ aNumber > 0 ] ]
			run: [ :n | n * (self matchFactorial: n - 1) ].
	]
]

{ #category : 'tests' }
MatchTest >> testBasicMatching [
	Match on: 12 match: [ :matcher | matcher
		case: #x matchVariable run: [ :x | self assert: x equals: 12 ].
	]
]

{ #category : 'tests' }
MatchTest >> testDictMatch [
	Match on: { #a -> 1. #b -> 2 } asDictionary match: [ :matcher | matcher
		case: { #a -> #x matchVariable. #b -> #y matchVariable } asDictionary run: [ :x :y |
			self assert: x equals: 1.
			self assert: y equals: 2.
		]
	]
]

{ #category : 'tests' }
MatchTest >> testFailedMatch [
	| result |
	result := #correct match
		cases: #(#correct #coret #wrong); guard: [ 1 = 2 ]; run: [ #case1 ];
		case: #correct; guard: [ 1 + 1 = 3 ]; run: [ #case2 ];
		case: #wrong; guard: [ 2 + 2 = 4 ]; run: [ #case3 ];
		case: #wrong; run: [ #case4 ].
	self assert: result equals: nil.
]

{ #category : 'tests' }
MatchTest >> testFailedMatchShort [
	| result |
	result := #correct match
		cases: #(#correct #coret #wrong) guard: [ 1 = 2 ] run: [ #case1 ];
		case: #correct guard: [ 1 + 1 = 3 ] run: [ #case2 ];
		case: #wrong guard: [ 2 + 2 = 4 ] run: [ #case3 ];
		case: #wrong run: [ #case4 ].
	self assert: result equals: nil.
]

{ #category : 'tests' }
MatchTest >> testListMatch [
	Match on: #(1 2 3) match: [ :matcher | matcher
		case: (#(#a #b #c) collect: #matchVariable) run: [ :a :b :c |
			self assert: a equals: 1.
			self assert: b equals: 2.
			self assert: c equals: 3.
		]
	]
]

{ #category : 'tests' }
MatchTest >> testMatchBlock [
	| result endRan |
	endRan := false.
	result := Match on: #correct match: [ :matcher | matcher
		cases: #(#correct #coret #wrong); guard: [ 1 = 2 ]; run: [ #case1 ];
		case: #correct; guard: [ 1 + 1 = 3 ]; run: [ #case2 ];
		case: #wrong; guard: [ 2 + 2 = 4 ]; run: [ #case3 ];
		case: #wrong; run: [ #case4 ];
		case: #correct; guard: [ 2 + 2 ~= 5 ]; run: [ #case5 ];
		run: [ #case6 ].
		endRan := true.
	].
	self assert: result equals: #case5.
	self deny: endRan.
]

{ #category : 'tests' }
MatchTest >> testMatchBlockShort [
	| result endRan |
	endRan := false.
	result := Match on: #correct match: [ :matcher | matcher
		cases: #(#correct #coret #wrong) guard: [ 1 = 2 ] run: [ #case1 ];
		case: #correct guard: [ 1 + 1 = 3 ] run: [ #case2 ];
		case: #wrong guard: [ 2 + 2 = 4 ] run: [ #case3 ];
		case: #wrong run: [ #case4 ];
		case: #correct guard: [ 2 + 2 ~= 5 ] run: [ #case5 ];
		run: [ #case6 ].
		endRan := true.
	].
	self assert: result equals: #case5.
	self deny: endRan.
]

{ #category : 'tests' }
MatchTest >> testMatchFactorial [
	{ 0 -> 1. 1 -> 1. 2 -> 2. 3 -> 6. 4 -> 24. 6 -> 720 } associationsDo: [ :assoc |
		self assert: (self matchFactorial: assoc key) equals: assoc value
	]
]

{ #category : 'tests' }
MatchTest >> testOtherwiseMatch [
	| result |
	result := #correct match
		cases: #(#correct #coret #wrong); guard: [ 1 = 2 ]; run: [ #case1 ];
		case: #correct; guard: [ 1 + 1 = 3 ]; run: [ #case2 ];
		case: #wrong; guard: [ 2 + 2 = 4 ]; run: [ #case3 ];
		case: #wrong; run: [ #case4 ];
		run: [ #case5 ].
	self assert: result equals: #case5.
]

{ #category : 'tests' }
MatchTest >> testOtherwiseMatchShort [
	| result |
	result := #correct match
		cases: #(#correct #coret #wrong) guard: [ 1 = 2 ] run: [ #case1 ];
		case: #correct guard: [ 1 + 1 = 3 ] run: [ #case2 ];
		case: #wrong guard: [ 2 + 2 = 4 ] run: [ #case3 ];
		case: #wrong run: [ #case4 ];
		run: [ #case5 ].
	self assert: result equals: #case5.
]

{ #category : 'tests' }
MatchTest >> testSuccessfulMatch [
	| result |
	result := #correct match
		cases: #(#correct #coret #wrong); guard: [ 1 = 2 ]; run: [ #case1 ];
		case: #correct; guard: [ 1 + 1 = 3 ]; run: [ #case2 ];
		case: #wrong; guard: [ 2 + 2 = 4 ]; run: [ #case3 ];
		case: #wrong; run: [ #case4 ];
		case: #correct; guard: [ 2 + 2 ~= 5 ]; run: [ #case5 ];
		run: [ #case6 ].
	self assert: result equals: #case5.
]

{ #category : 'tests' }
MatchTest >> testSuccessfulMatchShort [
	| result |
	result := #correct match
		cases: #(#correct #coret #wrong) guard: [ 1 = 2 ] run: [ #case1 ];
		case: #correct guard: [ 1 + 1 = 3 ] run: [ #case2 ];
		case: #wrong guard: [ 2 + 2 = 4 ] run: [ #case3 ];
		case: #wrong run: [ #case4 ];
		case: #correct guard: [ 2 + 2 ~= 5 ] run: [ #case5 ];
		run: [ #case6 ].
	self assert: result equals: #case5.
]

{ #category : 'tests' }
MatchTest >> testSwitchMatch [
	| result |
	result := Match new
		guard: [ 1 + 1 = 3 ]; run: [ #case1 ];
		guard: [ 2 + 2 = 3 ]; run: [ #case2 ];
		guard: [ 1 + 2 = 3 ]; run: [ #case3 ];
		run: [ #case4 ].
	self assert: result equals: #case3.
]

{ #category : 'tests' }
MatchTest >> testSwitchMatchShort [
	| result |
	result := Match new
		guard: [ 1 + 1 = 3 ] run: [ #case1 ];
		guard: [ 2 + 2 = 3 ] run: [ #case2 ];
		guard: [ 1 + 2 = 3 ] run: [ #case3 ];
		run: [ #case4 ].
	self assert: result equals: #case3.
]
