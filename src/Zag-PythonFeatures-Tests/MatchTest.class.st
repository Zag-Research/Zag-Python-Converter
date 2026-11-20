Class {
	#name : 'MatchTest',
	#superclass : 'TestCase',
	#category : 'Zag-PythonFeatures-Tests-Control Flow',
	#package : 'Zag-PythonFeatures-Tests',
	#tag : 'Control Flow'
}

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
