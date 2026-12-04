Class {
	#name : 'ZagToPythonConversionTest',
	#superclass : 'TestCase',
	#category : 'Zag-ToPython-Tests-Tests',
	#package : 'Zag-ToPython-Tests',
	#tag : 'Tests'
}

{ #category : 'asserting' }
ZagToPythonConversionTest >> assert: ast convertsTo: source [
	"Assert the provided Zag AST converts to the provided Python source."
	| actual |
	actual := ZagToPythonVisitor astToPythonSource: ast.
	self assert: actual equals: source.
]

{ #category : 'asserting' }
ZagToPythonConversionTest >> assert: ast convertsToAnyOf: sources [
	"Assert the provided Zag AST converts to the provided Python source."
	| actual |
	actual := ZagToPythonVisitor astToPythonSource: ast.
	self assert: (sources includes: actual).
]

{ #category : 'running' }
ZagToPythonConversionTest >> setUp [
	super setUp.
	"Put here a common initialization logic for tests"

	"Reset the ZagSendConverter dictionary, in case I added new converters."
	ZagSendConverter initialize.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testASArray [
	self assert: (ASArray statements: {
		ASRef variable: #a . ASRef variable: #b . ASRef variable: #c
	}) convertsTo: '[a, b, c]'
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testASArrayTuple [
	self assert: (ASSend target: (ASArray statements: {
		ASRef variable: #a . ASRef variable: #b . ASRef variable: #c
	}) selector: #immutableView) convertsTo: '(a, b, c)'
]

{ #category : 'tests - operations' }
ZagToPythonConversionTest >> testAddition [
	"Tests converting a simple addition expression."
	| ast expected |
	ast := ASSend target: (ASLiteral literal: 2) selector: #+ args: { ASLiteral literal: 3 }.
	expected := '2 + 3'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - operations' }
ZagToPythonConversionTest >> testAdditionMultiplication [
	"Tests converting a simple addition-multiplication expression, which does not require parentheses."
	| ast expected |
	ast := ASSend target: (ASLiteral literal: 2) selector: #+ args: {
		ASSend target: (ASLiteral literal: 3) selector: #* args: { ASLiteral literal: 4 }
	}.
	expected := '2 + 3 * 4'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - literals' }
ZagToPythonConversionTest >> testAdvancedFormattedStrings [
	| ast expected |
	ast := {
		ASLiteral literal: 'The number is '.
		ASSend target: (ASRef variable: #PythonStringFormatter) selector: #fromString:conversionType:format:
			args: { ASLiteral literal: '.2f'. ASLiteral literal: #ascii. ASRef variable: #n }.
		ASLiteral literal: '.'
	} reduceLeft: [ :accum :each | ASSend target: accum selector: #, args: { each } ].
	expected := 'f"The number is {n!a:.2f}."'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testArrayAccess [
	"Test converting accessing an array element using at:."
	| ast expected |
	ast := ASSend target: (ASRef variable: #a) selector: #at: args: { ASRef variable: #i }.
	expected := 'a[i - 1]'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testArrayLiteral [
	self assert: (ASLiteral literal: #('a' 'b' 'c')) convertsTo: '["a", "b", "c"]'
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testArrayPut [
	"Test converting setting an array element using at:put:."
	| ast expected |
	ast := ASSend target: (ASRef variable: #a) selector: #at:put: args: { ASRef variable: #i . ASRef variable: #v }.
	expected := 'a[i - 1] = v'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testAssert [
	"Tests converting a basic assert statement"
	| ast expected |
	ast := ASSend target: (
		ASBlockNode locals: #() body: {
			ASSend target: (ASRef variable: #x) selector: #~= args: { ASRef variable: #y } }
	) selector: #assert.
	expected := 'assert x != y'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testAssertDescription [
	"Tests converting an assert statement with a description"
	| ast expected |
	ast := ASSend target: (
		ASBlockNode locals: #() body: {
			ASSend target: (ASRef variable: #x) selector: #~= args: { ASRef variable: #y } }
	) selector: #assertWithDescription: args: { ASLiteral literal: 'test error message' }.
	expected := 'assert x != y, "test error message"'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - basic expressions' }
ZagToPythonConversionTest >> testAssign [
	"Test that an ASAssign converts correctly."
	| ast expected |
	ast := ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1).
	expected := 'x = 1'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - basic expressions' }
ZagToPythonConversionTest >> testAssignCapture [
	"Test that capturing the value of an ASAssign converts correctly."
	| ast expected |
	ast := ASSend target: (ASLiteral literal: 1) selector: #+ args: {
		ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 2)}.
	expected := '1 + (x := 2)'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - basic expressions' }
ZagToPythonConversionTest >> testAssignMultiple [
	"Test that assigning multiple variables converts properly."
	| ast expected1 expected2 actual |
	ast := ASAssign variable: (ASRef variable: #x) expression: (
		ASAssign variable: (ASRef variable: #y) expression: (ASLiteral literal: 2)).
	expected1 := 'x = (y := 2)'. "what the visitor pattern would generate, and still fully functional"
	expected2 := 'x = y = 2'. "more idiomatic, but very hard to generate with this architecture"
	actual := ZagToPythonVisitor astToPythonSource: ast.
	self assert: ({ expected1. expected2 } includes: actual).
]

{ #category : 'tests - operations' }
ZagToPythonConversionTest >> testAssociativeAddition1 [
	"Tests converting a simple 3-argument addition expression."
	"The brackets here aren't necessary, but would only arise if the user specifically put them there."
	"Therefore, I am allowing them to be included or omitted."
	| ast expected1 expected2 actual |
	ast := ASSend target: (ASLiteral literal: 2) selector: #+ args: {
		ASSend target: (ASLiteral literal: 3) selector: #+ args: { ASLiteral literal: 4 } }.
	expected1 := '2 + (3 + 4)'.  expected2 := '2 + 3 + 4'.
	actual := ZagToPythonVisitor astToPythonSource: ast.
	self assert: ({ expected1. expected2 } includes: actual).
]

{ #category : 'tests - operations' }
ZagToPythonConversionTest >> testAssociativeAddition2 [
	"Tests converting a simple 3-argument addition expression."
	| ast expected |
	ast := ASSend target: (
		ASSend target: (ASLiteral literal: 2) selector: #+ args: { ASLiteral literal: 3 })
	selector: #+ args: { ASLiteral literal: 4 }.
	expected := '2 + 3 + 4'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests' }
ZagToPythonConversionTest >> testAttribute [
	"Tests that zero-argument sends are converted to attributes (e.g. 'a b' -> 'a.b')."
	self assert: (ASSend target: (ASRef variable: #a) selector: #b) convertsTo: 'a.b'.
]

{ #category : 'tests - literals' }
ZagToPythonConversionTest >> testBasicFormattedStrings [
	| ast expected |
	ast := {
		ASLiteral literal: 'Hello '.
		ASSend target: (ASRef variable: #name) selector: #asString.
		ASLiteral literal: '!'
	} reduceLeft: [ :accum :each | ASSend target: accum selector: #, args: { each } ].
	expected := 'f"Hello {name}!"'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - literals' }
ZagToPythonConversionTest >> testBooleanLiterals [
	"Test that true/false literals convert properly."
	self assert: (ASLiteral literal: true) convertsTo: 'True'.
	self assert: (ASLiteral literal: false) convertsTo: 'False'.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testBreak [
	self assert: (ASSend target: (ASRef variable: #bc) selector: #break) convertsTo: 'break'.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testBytearray [
	self assert: (ASSend
		target: (ASRef variable: #ByteArray)
		selector: #fromNumberOrString:
		args: { ASLiteral literal: 10 }
	) convertsTo: 'bytearray(10)'
]

{ #category : 'tests - literals' }
ZagToPythonConversionTest >> testBytesLiteral [
	"Tests that the asByteArray converts into a bytes literal."
	self assert: (ASSend target: (ASLiteral literal: 'hello') selector: #asByteArray) convertsTo: 'b"hello"'.
	self assert: (ASSend target: (ASRef variable: #s) selector: #asByteArray) convertsTo: 'bytearray(s)'.
]

{ #category : 'tests' }
ZagToPythonConversionTest >> testComment [
	| ast expected |
	ast := ASComment text: 'test comment'.
	expected := '# test comment'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - literals' }
ZagToPythonConversionTest >> testComplexNumberLiteral [
	"Test that complex number literals convert properly."
	| ast expected |
	ast := ASSend target: (ASLiteral literal: 10) selector: #i.
	expected := '10j'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - operations' }
ZagToPythonConversionTest >> testConcatenation [
	"Tests converting a simple string concatenation expression."
	| ast |
	ast := ASSend target: (ASLiteral literal: 'a') selector: #, args: { ASLiteral literal: 'b' }.
	self assert: ast convertsToAnyOf: #('"a" + "b"' '"a" "b"' 'f"ab"').
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testContinue [
	self assert: (ASSend target: (ASRef variable: #bc) selector: #continue) convertsTo: 'continue'.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testCopyFromTo [
	"Tests converting the copyFrom:To: message."
	self assert: (ASSend
		target: (ASRef variable: #a)
		selector: #copyFrom:to:
		args: { ASRef variable: #b . ASRef variable: #c } 
	) convertsTo: 'a[b - 1:c]'.
]

{ #category : 'tests - functions' }
ZagToPythonConversionTest >> testCustomCallArgAndSplat [
	| ast expected |
	ast := ASSend target: (ASRef variable: #a) selector: #valueWithArguments: args: {
		ASSend target: (ASArray statements: { ASRef variable: #b }) selector: #, args: { ASRef variable: #c } }.
	expected := 'a(b, *c)'.
	self assert: ast convertsTo: expected.
	
]

{ #category : 'tests - functions' }
ZagToPythonConversionTest >> testCustomCallLarge [
	| ast expected |
	ast := ASSend target: (ASRef variable: #a) selector: #valueWithArguments: args: {
		ASArray statements: (#(#b #c #d #e #f #g) collect: [ :v | ASRef variable: v ])}.
	expected := 'a(b, c, d, e, f, g)'.
	self assert: ast convertsTo: expected.
	
]

{ #category : 'tests - functions' }
ZagToPythonConversionTest >> testCustomCallSmall [
	| ast expected |
	ast := ASSend target: (ASRef variable: #a) selector: #value:value: args: {
		ASRef variable: #b. ASRef variable: #c }.
	expected := 'a(b, c)'.
	self assert: ast convertsTo: expected.
	
]

{ #category : 'tests - functions' }
ZagToPythonConversionTest >> testCustomCallSplat [
	| ast expected |
	ast := ASSend target: (ASRef variable: #a) selector: #valueWithArguments: args: {
		ASRef variable: #b }.
	expected := 'a(*b)'.
	self assert: ast convertsTo: expected.
	
]

{ #category : 'tests - functions' }
ZagToPythonConversionTest >> testCustomFunction [
	| ast expected n math |
	n := ASRef variable: #n.
	math := ASSend target: (ASSend target: n selector: #* args: {
		ASSend target: n selector: #+, args: { ASLiteral literal: 1 }
	}) selector: #/ args: { ASLiteral literal: 2 }.
	ast := ASAssign variable: (ASRef variable: #triangular) expression: (
		ASBlockNode arguments: { n } locals: #() body: { ASSend target: (
			ASBlockNode arguments: { ASRef variable: ZagTSFunctionConverter returnParameterName } locals: #() body: {
			ASSend
				target: (ASRef variable: ZagTSFunctionConverter returnParameterName )
				selector: #value:
				args: { math }
	}) selector: #valueWithReturn}).
	expected := 'def triangular(n):
	return n * (n + 1) / 2
'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - basic expressions' }
ZagToPythonConversionTest >> testDatatypeConversion [
	"Ensures datatype conversions can be converted."
	| ast expected |
	ast := ASSend target: (ASLiteral literal: 1) selector: #asString.
	expected := 'str(1)'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - basic expressions' }
ZagToPythonConversionTest >> testDeleteSlice [
	"Tests that zwRemoveFrom:to: and its by: version can be converted, without #end."
	| ast1 ast2 |
	ast1 := ASSend target: (ASRef variable: #a) selector: #zwRemoveFrom:to: args: { 
		ASRef variable: #b . ASRef variable: #c }.
	ast2 := ASSend target: (ASRef variable: #a) selector: #zwRemoveFrom:to:by: args: {
		ASRef variable: #b . ASRef variable: #c . ASRef variable: #d }.
	self assert: ast1 convertsTo: 'del a[b:c]'.
	self assert: ast2 convertsTo: 'del a[b:c:d]'.
]

{ #category : 'tests - basic expressions' }
ZagToPythonConversionTest >> testDeleteSliceEnd [
	"Tests that zwRemoveFrom:to: and its by: version can be converted, with #end."
	| ast1 ast2 |
	ast1 := ASSend target: (ASRef variable: #a) selector: #zwRemoveFrom:to: args: { 
		ASRef variable: #b . ASLiteral literal: #end }.
	ast2 := ASSend target: (ASRef variable: #a) selector: #zwRemoveFrom:to:by: args: {
		ASRef variable: #b . ASLiteral literal: #end . ASRef variable: #d }.
	self assert: ast1 convertsTo: 'del a[b:]'.
	self assert: ast2 convertsTo: 'del a[b::d]'.
]

{ #category : 'tests - basic expressions' }
ZagToPythonConversionTest >> testDeleteSubscript [
	"Tests that zwRemoveAt: & removeKey: convert into del statements."
	| ast1 ast2 expected |
	ast1 := ASSend target: (ASRef variable: #a) selector: #zwRemoveAt: args: { ASRef variable: #b }.
	ast2 := ASSend target: (ASRef variable: #a) selector: #removeKey: args: { ASRef variable: #b }.
	expected := 'del a[b]'.
	self assert: ast1 convertsTo: expected.
	self assert: ast2 convertsTo: expected.
]

{ #category : 'tests - literals' }
ZagToPythonConversionTest >> testDictionaryLiteral [
	"Tests that (literal array) asDictionary converts to a dictionary literal."
	| source expected |
	source := ASSend target: (ASArray statements: {
		ASSend target: (ASLiteral literal: 'a') selector: #-> args: { ASRef variable: #b }
	}) selector: #asDictionary.
	expected := '{"a": b}'.
	self assert: source convertsTo: expected.
]

{ #category : 'tests - literals' }
ZagToPythonConversionTest >> testEllipsis [
	self assert: (ASLiteral literal: Ellipsis) convertsTo: 'Ellipsis'.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testElse [
	"Tests that an ifFalse: statement can be converted to if/else."
	| ast expected |
	ast := ASSend target: (
		ASSend target: (ASRef variable: #x) selector: #> args: { ASRef variable: #y }
	) selector: #ifFalse: args: {
		ASBlockNode locals: #() body: { ASReturn expression: (ASLiteral literal: -1) }
	}.
	expected := 'if x > y:
	pass
else:
	return -1
'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testEnsure [
	self assert: (ASSend
		target: (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1) })
		selector: #ensure:
		args: { (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 2) }) })
	convertsTo: 'try:
	x = 1
finally:
	x = 2
'
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testEnsureClosesAfter [
	"Ensure the ensureClosesAfter: message converts to a with statement."
	self assert: (ASSend
		target: (ASBlockNode locals: #() body: { ASRef variable: #a })
		selector: #ensureClosesAfter: 
		args: { ASBlockNode arguments: { ASRef variable: #b } locals: #() body: { 
			ASAssign variable: (ASRef variable: #c) expression: (ASLiteral literal: 1) } })
	convertsTo: 'with a as b:
	c = 1
'.
]

{ #category : 'tests - full programs' }
ZagToPythonConversionTest >> testFToC [
	"Tests converting a Fahrenheit-to-Celsius converter to Python."
	| ast expected |
	ast := ASMethodNode selector: #main
			locals: {(ASRef variable: #tempF) . (ASRef variable: #tempC)} body: {
		ASAssign variable: (ASRef variable: #tempF) expression: (
			ASSend target: (
				ASSend target: (ASSend target: (ASRef variable: #UIManager) selector: #default args: #())
					selector: #request: args: { ASLiteral literal: 'Input temp in F: ' }) selector: #asNumber).
		ASAssign variable: (ASRef variable: #tempC) expression: (
			ASSend target: (
				ASSend target: (ASRef variable: #tempF) selector: #- args: { ASLiteral literal: 32 }
			) selector: #/ args: { ASLiteral literal: 1.8 }).
		ASCascade target: (ASRef variable: #Transcript) sends: {
			ASSend selector: #show: args: { ASRef variable: #tempC }.
			ASSend selector: #cr args: #()
		}
	}.
	expected := 'tempF = float(input("Input temp in F: "))
tempC = (tempF - 32) / 1.8
print(tempC)
'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testForEach [
	"Tests converting a basic for-each loop."
	| ast expected |
	ast := ASSend target: (ASRef variable: #c) selector: #do: args: {
		ASBlockNode arguments: { ASRef variable: #each } locals: #() body: {
			ASCascade target: (ASRef variable: #Transcript) sends: {
				ASSend selector: #show: args: { ASRef variable: #each }.
				ASSend selector: #cr args: #().
			}
		}
	}.
	expected := 'for each in c:
	print(each)
'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testForEachWithBreak [
	"Tests converting a basic for-each loop."
	| ast expected |
	ast := ASSend target: (ASRef variable: #c) selector: #doWithBreak: args: {
		ASBlockNode arguments: { ASRef variable: #each } locals: #() body: {
			ASCascade target: (ASRef variable: #Transcript) sends: {
				ASSend selector: #show: args: { ASRef variable: #each }.
				ASSend selector: #cr args: #().
			}
		}
	}.
	expected := 'for each in c:
	print(each)
'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - full programs' }
ZagToPythonConversionTest >> testGuessingGame [
	"Tests converting a simple guessing game program."
	"This is only partially implemented so far."
	| ast expected |
	ast := ASMethodNode selector: #main arguments: #() locals: {
		ASRef variable: #secret. ASRef variable: #guess. ASRef variable: #guesses
	} body: {
		ASAssign variable: (ASRef variable: #secret) expression: (ASLiteral literal: 42).
		ASAssign variable: (ASRef variable: #guess) expression: (ASSend target: (ASLiteral literal: 1) selector: #negated args: #()).
		ASAssign variable: (ASRef variable: #guesses) expression: (ASLiteral literal: 7).
		ASSend target: ( ASBlockNode arguments: #() locals: #() body: {
			ASSend target: (
				ASSend target: (ASRef variable: #guess) selector: #~= args: { ASRef variable: #secret }
			) selector: #pythonAnd: args: { ASBlockNode arguments: #() locals: #() body: {
				ASSend target: (ASRef variable: #guesses) selector: #> args: { ASLiteral literal: 0 }
			}}
		}) selector: #whileTrue: args: { ASBlockNode arguments: #() locals: #() body: {
			ASAssign variable: (ASRef variable: #guess) expression: (
				ASSend target: (
					ASSend target: (ASSend target: (ASRef variable: #UIManager) selector: #default args: #())
						selector: #request: args: { ASLiteral literal: 'Enter guess: ' }) selector: #asInteger).
			ASAssign variable: (ASRef variable: #guesses) expression: (
				ASSend target: (ASRef variable: #guesses) selector: #- args: { ASLiteral literal: 1 }
			)
		}}
	}.
	expected := 'secret = 42
guess = -1
guesses = 7
while guess != secret and guesses > 0:
	guess = int(input("Enter guess: "))
	guesses = guesses - 1

'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testIf [
	"Tests that an ifTrue: statement can be converted to if/else."
	| ast expected |
	ast := ASSend target: (
		ASSend target: (ASRef variable: #x) selector: #> args: { ASRef variable: #y }
	) selector: #ifTrue: args: {
		ASBlockNode locals: #() body: { ASReturn expression: (ASLiteral literal: 1) }
	}.
	expected := 'if x > y:
	return 1
'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testIfElse [
	"Tests that an ifTrue:ifFalse: statement can be converted to if/else."
	| ast expected |
	ast := ASSend target: (
		ASSend target: (ASRef variable: #x) selector: #> args: { ASRef variable: #y }
	) selector: #ifTrue:ifFalse: args: {
		ASBlockNode locals: #() body: { ASReturn expression: (ASLiteral literal: 1) }.
		ASBlockNode locals: #() body: { ASReturn expression: (ASLiteral literal: -1) }
	}.
	expected := 'if x > y:
	return 1
else:
	return -1
'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testIfElseReversed [
	"Tests that an ifFalse:ifTrue: statement can be converted to if/else."
	| ast expected |
	ast := ASSend target: (
		ASSend target: (ASRef variable: #x) selector: #> args: { ASRef variable: #y }
	) selector: #ifFalse:ifTrue: args: {
		ASBlockNode locals: #() body: { ASReturn expression: (ASLiteral literal: -1) }.
		ASBlockNode locals: #() body: { ASReturn expression: (ASLiteral literal: 1) }
	}.
	expected := 'if x > y:
	return 1
else:
	return -1
'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testIfExpression [
	"Tests that an ifTrue:ifFalse: expression can be converted to an if/else expression."
	| ast expected |
	ast := ASAssign variable: (ASRef variable: #z) expression: (ASSend target: (
		ASSend target: (ASRef variable: #x) selector: #> args: { ASRef variable: #y }
	) selector: #ifTrue:ifFalse: args: {
		ASBlockNode locals: #() body: { ASLiteral literal: 1 }.
		ASBlockNode locals: #() body: { ASLiteral literal: -1 }
	}).
	expected := 'z = 1 if x > y else -1'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testIfPass [
	"Tests that an ifTrue: statement with an empty block can be converted to if/else, and that pass is outputted."
	| ast expected |
	ast := ASSend target: (
		ASSend target: (ASRef variable: #x) selector: #> args: { ASRef variable: #y }
	) selector: #ifTrue: args: {
		ASBlockNode locals: #() body: { }
	}.
	expected := 'if x > y:
	pass
'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests' }
ZagToPythonConversionTest >> testIndent [
	"Tests that indents can be set."
	| ast expected actual |
	ast := ASMethodNode selector: #main locals: { ASRef variable: #x } body: { ASRef variable: #x }.
	actual := String streamContents: [ :stream | ZagToPythonVisitor new resultStream: stream; indentLevel: 1; visit: ast ].
	expected := '	x
'.
	self assert: actual equals: expected.
]

{ #category : 'tests - basic expressions' }
ZagToPythonConversionTest >> testInput [
	"Ensures the input statement can be converted to."
	| ast expected |
	ast := ASAssign variable: (ASRef variable: #result) expression: (
		ASSend target: (ASSend target: (ASRef variable: #UIManager) selector: #default) selector: #request: args: {
			ASLiteral literal: '[input prompt]'
		}
	).
	expected := 'result = input("[input prompt]")'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - literals' }
ZagToPythonConversionTest >> testListLiteral [
	"Tests that (literal array) asOrderedCollection converts to a list literal."
	| source1 source2 |
	source1 := ASSend target: ((1 to: 4) collect: [ :each | ASLiteral literal: each ] as: ASArray) selector: #asOrderedCollection.
	source2 := ASSend target: (ASLiteral literal: #(1 2 3 4)) selector: #asOrderedCollection.
	self assert: source1 convertsTo: '[1, 2, 3, 4]'.
	self assert: source2 convertsTo: '[1, 2, 3, 4]'.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testMatch [
	| assignBlock ast expected |
	assignBlock := [ :name :value | ASBlockNode locals: #() body: { 
		ASAssign variable: (ASRef variable: name) expression: (ASLiteral literal: value) } ].
	ast := ASSend target: (ASRef variable: #Match) selector: #on:match: args: { ASRef variable: #a.
		ASBlockNode arguments: { ASRef variable: #arg } locals: #() body: {
			ASCascade target: (ASRef variable: #arg) sends: {
				ASSend selector: #case:guard:run: args: {
					ASLiteral literal: 10. ASRef variable: #b. assignBlock value: #x value: 0 }.
				ASSend selector: #cases:run: args: { 
					ASArray statements: { ASLiteral literal: 11. ASLiteral literal: 12. ASArray statements: { 
						ASSend target: (ASLiteral literal: #e) selector: #matchVariable.
						ASSend target: (ASArray statements: {
							ASSend target: (ASRef variable: #f) selector: #-> args: { ASRef variable: #g }
						}) selector: #asDictionary } }.
					(assignBlock value: #x value: 1) arguments: (#(#e #f #g) collect: [ :v | 
						ASRef variable: v ]) }.
				ASSend selector: #run: args: { assignBlock value: #x value: 2 }
			}
		}
	}.
	expected := 'match a:
	case 10 if b:
		x = 0
	case 11 | 12 | [e, {f: g}]:
		x = 1
	case _:
		x = 2
'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testMatchAssign [
	"Tests converting the statement that matches with 'as' are converted to."
	| ast expected |
	ast := ASSend target: (ASRef variable: #Match) selector: #on:match: args: {
		ASAssign variable: (ASRef variable: #b) expression: (ASRef variable: #a).
		ASBlockNode arguments: { ASRef variable: #arg } locals: #() body: {
			ASCascade target: (ASRef variable: #arg) sends: {
				ASSend selector: #case:run: args: {
					ASLiteral literal: 10. ASBlockNode locals: #() body: { 
						ASAssign variable: (ASRef variable: #x) expression: (ASRef variable: #b) } }.
			}
		}
	}.
	expected := 'match b := a:
	case 10:
		x = b
'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - literals' }
ZagToPythonConversionTest >> testMultilineStringLiteral [
	"Test that string literals convert properly."
	| ast expected |
	ast := ASLiteral literal: 'test
multiline
literal'.
	expected := '"""test
multiline
literal"""'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - operations' }
ZagToPythonConversionTest >> testMultiplicationAddition [
	"Tests converting a simple addition-multiplication expression, which requires brackets."
	| ast expected |
	ast := ASSend target: (ASLiteral literal: 2) selector: #* args: {
		ASSend target: (ASLiteral literal: 3) selector: #+ args: { ASLiteral literal: 4 }
	}.
	expected := '2 * (3 + 4)'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - operations' }
ZagToPythonConversionTest >> testNegatedAddition [
	"Tests converting a simple addition expression, with a negated argument."
	| ast expected |
	ast := ASSend target: (ASRef variable: #x) selector: #+ args: {
		ASSend target: (ASRef variable: #y) selector: #negated args: #() }.
	expected := 'x + -y'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - literals' }
ZagToPythonConversionTest >> testNilLiteral [
	"Test that nil literals convert properly."
	| ast expected |
	ast := ASLiteral literal: nil.
	expected := 'None'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - literals' }
ZagToPythonConversionTest >> testNotImplemented [
	self assert: (ASLiteral literal: NotImplemented) convertsTo: 'NotImplemented'.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testOnDo [
	self assert: (ASSend
		target: (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1) })
		selector: #on:do:
		args: { ASLiteral literal: Error. ASBlockNode arguments: { ASRef variable: #e } locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 2) } })
	convertsTo: 'try:
	x = 1
except Exception as e:
	x = 2
'
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testOnDoElse [
	self assert: (ASSend
		target: (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1)
		}) selector: #on:do:else:
		args: { ASLiteral literal: Error. ASBlockNode arguments: { ASRef variable: #e } locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 2)
		}. ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 3)
		}}) convertsTo: 'try:
	x = 1
except Exception as e:
	x = 2
else:
	x = 3
' 
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testOnErrorDo [
	self assert: (ASSend
		target: (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1) })
		selector: #onErrorDo:
		args: { (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 2) }) })
	convertsTo: 'try:
	x = 1
except:
	x = 2
'
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testOnErrorDoElse [
	self assert: (ASSend
		target: (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1)
		}) selector: #onErrorDo:else:
		args: { ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 2)
		}. ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 3)
		}}) convertsTo: 'try:
	x = 1
except:
	x = 2
else:
	x = 3
' 
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testOnErrorDoEnsure [
	self assert: (ASSend
		target: (ASBlockNode locals: #() body: { ASSend
			target: (ASBlockNode locals: #() body: {
				ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1) })
			selector: #onErrorDo:
			args: { (ASBlockNode locals: #() body: {
				ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 2) }) } })
		selector: #ensure: args: { ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 3) }
		})
	convertsTo: 'try:
	x = 1
except:
	x = 2
finally:
	x = 3
'
]

{ #category : 'tests - basic expressions' }
ZagToPythonConversionTest >> testPrint [
	"Ensures the print statement can be converted to."
	| ast expected |
	ast := ASCascade target: (ASRef variable: #Transcript) sends: {
		ASSend selector: #show: args: { ASRef variable: #out }.
		ASSend selector: #cr args: nil.
	}.
	expected := 'print(out)'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - basic expressions' }
ZagToPythonConversionTest >> testReservedRef [
	"Test that ASRef does not lead to printing a reserved word."
	| ast actual |
	ast := ASRef variable: #if.
	actual := ZagToPythonVisitor astToPythonSource: ast.
	self deny: actual = 'if' description:
		'"if" is a reserved word & can''t be a variable name.  Another name must be used.'.
]

{ #category : 'tests - literals' }
ZagToPythonConversionTest >> testSetLiteral [
	"Tests that (literal array) asSet converts to a set literal."
	| source1 source2 expecteds |
	source1 := ASSend target: ((1 to: 3) collect: [ :each | ASLiteral literal: each ] as: ASArray) selector: #asSet.
	source2 := ASSend target: (ASLiteral literal: #(1 2 3)) selector: #asSet.
	expecteds := #('{1, 2, 3}' '{1, 3, 2}' '{2, 1, 3}' '{2, 3, 1}' '{3, 1, 2}' '{3, 2, 1}').
	self assert: source1 convertsToAnyOf: expecteds.
	self assert: source2 convertsToAnyOf: expecteds.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testSignal [
	self assert: (ASSend target: (ASRef variable: #x) selector: #signal) convertsTo: 'raise x'
]

{ #category : 'tests - literals' }
ZagToPythonConversionTest >> testStringLiteral [
	"Test that string literals convert properly."
	| ast expected |
	ast := ASLiteral literal: 'Hello, world!'.
	expected := '"Hello, world!"'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testSwitch [
	"Tests converting a swich statement."
	| ast expected |
	ast := ASSend target: (ASArray statements: {
		ASSend target: (ASLiteral literal: 0) selector: #-> args: {
			ASBlockNode arguments: #() locals: #() body: {ASReturn expression: (ASLiteral literal: 1)}}.
		ASSend target: (ASSend target: (ASRef variable: #x) selector: #>= args: { ASLiteral literal: 0 })
			selector: #-> args: {
				ASBlockNode arguments: #() locals: #() body: {ASReturn expression: (ASLiteral literal: 2)}}.
		ASSend target: (ASLiteral literal: true) selector: #-> args: {
			ASBlockNode arguments: #() locals: #() body: {ASReturn expression: (ASLiteral literal: 3)}}.
	}) selector: #switch.

	expected := 'if 0:
	return 1
elif x >= 0:
	return 2
else:
	return 3
'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testSwitchOutput [
	"Tests the outputIfElse: message."
	| switch actual expected |
	switch := {
		(ASLiteral literal: 0)
			-> (ASBlockNode arguments: #() locals: #() body: {ASReturn expression: (ASLiteral literal: 1)}).
		(ASSend target: (ASRef variable: #x) selector: #>= args: { ASLiteral literal: 0 })
			-> (ASBlockNode arguments: #() locals: #() body: {ASReturn expression: (ASLiteral literal: 2)}).
		true -> (ASBlockNode arguments: #() locals: #() body: {ASReturn expression: (ASLiteral literal: 3)}).
	}.
	actual := String streamContents: [ :stream | | visitor |
		visitor := ZagToPythonVisitor new resultStream: stream.
		ZagIfElseConverter new acceptStatement: switch asVisitor: visitor.
	].
	expected := 'if 0:
	return 1
elif x >= 0:
	return 2
else:
	return 3
'.
	self assert: actual equals: expected.
]

{ #category : 'tests - literals' }
ZagToPythonConversionTest >> testTemplateFormattedStrings [
	| ast expected |
	ast := ASSend target: (ASRef variable: #PythonStringTemplate) selector: #parts: args: {
		ASArray statements: {
			ASLiteral literal: 'The number is '.
			ASSend target: (ASRef variable: #PythonStringInterpolation) selector: #value:sourcePart: 
				args: { ASRef variable: #n. ASLiteral literal: 'n!a:.2f' }.
			ASLiteral literal: '.' }}.
	expected := 't"The number is {n!a:.2f}."'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - basic expressions' }
ZagToPythonConversionTest >> testToExclusive [
	"Tests converting the #toExclusive: message to Python."
	| ast expected |
	ast := ASSend
		target: (ASRef variable: #a)
		selector: #toExclusive:
		args: { ASRef variable: #b }.
	expected := 'range(a, b)'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - basic expressions' }
ZagToPythonConversionTest >> testToExclusiveBy [
	"Tests converting the #toExclusive:by: message to Python."
	| ast expected |
	ast := ASSend
		target: (ASRef variable: #a)
		selector: #toExclusive:by:
		args: { ASRef variable: #b . ASRef variable: #c }.
	expected := 'range(a, b, c)'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - basic expressions' }
ZagToPythonConversionTest >> testToInclusive [
	"Tests converting the #to: message to Python."
	| ast expected |
	ast := ASSend
		target: (ASRef variable: #a)
		selector: #to:
		args: { ASRef variable: #b }.
	expected := 'range(a, (b) + 1)'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - basic expressions' }
ZagToPythonConversionTest >> testToInclusiveBy [
	"Tests converting the #to:by: message to Python."
	| ast expected |
	ast := ASSend
		target: (ASRef variable: #a)
		selector: #to:by:
		args: { ASRef variable: #b . ASRef variable: #c }.
	expected := 'range(a, (b) + 1, c)'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - operations' }
ZagToPythonConversionTest >> testTripleSubtraction1 [
	"Tests converting a simple 3-argument subtraction expression."
	| ast expected |
	ast := ASSend target: (ASLiteral literal: 2) selector: #- args: {
		ASSend target: (ASLiteral literal: 3) selector: #- args: { ASLiteral literal: 4 } }.
	expected := '2 - (3 - 4)'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - operations' }
ZagToPythonConversionTest >> testTripleSubtraction2 [
	"Tests converting a simple 3-argument subtraction expression."
	| ast expected |
	ast := ASSend target: (
		ASSend target: (ASLiteral literal: 2) selector: #- args: { ASLiteral literal: 3 })
	selector: #- args: { ASLiteral literal: 4 }.
	expected := '2 - 3 - 4'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testTryMultipleExcept [
	"Tests that an appropriate onErrorDo: message can be converted to try with multiple excepts"
	| ast expected assign exceptionRef switchPart |
	assign := [ :val | ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: val) ].
	exceptionRef := ASRef variable: ZagTSTryConverter exceptSwitchVariableName.
	switchPart := [ :class :val | ASSend
		target: (ASSend target: exceptionRef selector: #isKindOf: args: { ASLiteral literal: class })
		selector: #->
		args: { ASBlockNode arguments: { ASRef variable: #e } locals: #() body: { assign value: val }} ].
	ast := ASSend target: (
		ASBlockNode locals: #() body: { assign value: 1 }
	) selector: #on:do: args: { ASLiteral literal: Exception. ASBlockNode arguments: { exceptionRef } locals: #() body: { 
		ASSend target: (ASArray statements: {
			switchPart value: Error value: 2.
			switchPart value: ArithmeticError value: 3.
		}) selector: #switch
	} }.
	expected := 'try:
	x = 1
except Exception as e:
	x = 2
except ArithmeticError as e:
	x = 3
'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testTupleLiteral [
	self assert:
		(ASSend target: (ASLiteral literal: #('a' 'b' 'c')) selector: #immutableView)
		convertsTo: '("a", "b", "c")'
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testWhileFalse [
	"Test converting a while loop."
	| ast expected |
	ast := ASSend target: (
		ASBlockNode locals: #() body: {
			ASSend target: (ASRef variable: #x) selector: #< args: { ASLiteral literal: 0 }
		}
	) selector: #whileFalse: args: {
		ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (
				ASSend target: (ASRef variable: #x) selector: #- args: { ASLiteral literal: 1 }
			)
		}
	}.
	expected := 'while not x < 0:
	x = x - 1
'. "TODO update this once I add augmented assigns"
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testWhileTrue [
	"Test converting a while loop."
	| ast expected |
	ast := ASSend target: (
		ASBlockNode locals: #() body: {
			ASSend target: (ASRef variable: #x) selector: #> args: { ASLiteral literal: 0 }
		}
	) selector: #whileTrue: args: {
		ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (
				ASSend target: (ASRef variable: #x) selector: #- args: { ASLiteral literal: 1 }
			)
		}
	}.
	expected := 'while x > 0:
	x = x - 1
'. "TODO update this once I add augmented assigns"
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - control flow' }
ZagToPythonConversionTest >> testWhileTrueWithBreak [
	"Test converting a while loop."
	| ast expected |
	ast := ASSend target: (
		ASBlockNode locals: #() body: {
			ASSend target: (ASRef variable: #x) selector: #> args: { ASLiteral literal: 0 }
		}
	) selector: #whileTrueWithBreak: args: {
		ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (
				ASSend target: (ASRef variable: #x) selector: #- args: { ASLiteral literal: 1 }
			)
		}
	}.
	expected := 'while x > 0:
	x = x - 1
'. "TODO update this once I add augmented assigns"
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testZWArrayAccess [
	"Test converting accessing an array element using zwAt:."
	| ast expected |
	ast := ASSend target: (ASRef variable: #a) selector: #zwAt: args: { ASRef variable: #i }.
	expected := 'a[i]'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testZWArrayPut [
	"Test converting setting an array element using zwAt:put:."
	| ast expected |
	ast := ASSend target: (ASRef variable: #a) selector: #zwAt:put: args: { ASRef variable: #i . ASRef variable: #v }.
	expected := 'a[i] = v'.
	self assert: ast convertsTo: expected.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testZWAtInterval [
	"Tests converting the zwAt: message with an interval argument."
	self assert: (ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASSend target: (ASRef variable: #b) selector: #toExclusive: args: { ASRef variable: #c } } 
	) convertsTo: 'a[b:c]'.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testZWAtIntervalEnd [
	"Tests converting the zwAt: message with a nil-end interval argument."
	self assert: (ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASSend target: (ASRef variable: #b) selector: #to: args: { ASLiteral literal: nil } } 
	) convertsTo: 'a[b:]'.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testZWAtIntervalInclusive [
	"Tests converting the zwAt: message with an inclusive interval argument."
	self assert: (ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASSend target: (ASRef variable: #b) selector: #to: args: { ASRef variable: #c } } 
	) convertsTo: 'a[b:(c) + 1]'.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testZWAtIntervalStep [
	"Tests converting the zwAt: message with a interval argument with a step."
	self assert: (ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASSend target: (ASRef variable: #b) selector: #toExclusive:by: args: {
			ASRef variable: #c . ASRef variable: #d } } 
	) convertsTo: 'a[b:c:d]'.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testZWAtMultiple [
	"Tests converting the zwAt: message with an interval argument."
	self assert: (ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASArray statements: {
			ASSend target: (ASRef variable: #b) selector: #toExclusive: args: { ASRef variable: #c }.
			ASRef variable: #d
	} }) convertsTo: 'a[b:c, d]'.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testZWAtSingleElementTuple [
	"Tests converting the zwAt: message with an interval argument."
	self assert: (ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASArray statements: {
			ASRef variable: #b
	} }) convertsTo: 'a[b,]'.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testZWAtSplat [
	"Tests that the special zwAt: splat notation can be converted to Python."
	self assert: (ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASCascade target: (ASSend target: (ASRef variable: #OrderedCollection) selector: #new) sends: {
			ASSend selector: #addAll: args: { ASRef variable: #b }.
			ASSend selector: #add: args: { ASRef variable: #c }.
			ASSend selector: #yourself args: #()
		} asOrderedCollection }) convertsTo: 'a[*b, c]'
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testZWCopyFromTo [
	"Tests converting the zwCopyFrom:to: message."
	self assert: (ASSend
		target: (ASRef variable: #a)
		selector: #zwCopyFrom:to:
		args: { ASRef variable: #b . ASRef variable: #c } 
	) convertsTo: 'a[b:c]'.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testZWCopyFromToBy [
	"Tests converting the zwCopyFrom:to:by: message."
	self assert: (ASSend
		target: (ASRef variable: #a)
		selector: #zwCopyFrom:to:by:
		args: { ASRef variable: #b . ASRef variable: #c . ASRef variable: #d } 
	) convertsTo: 'a[b:c:d]'.
]

{ #category : 'tests - arrays' }
ZagToPythonConversionTest >> testZWCopyFromToEnd [
	"Tests converting the zwCopyFrom:to: with a nil argument."
	self assert: (ASSend
		target: (ASRef variable: #a)
		selector: #zwCopyFrom:to:
		args: { ASRef variable: #b . ASLiteral literal: nil } 
	) convertsTo: 'a[b:]'.
]
