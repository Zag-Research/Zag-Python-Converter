Class {
	#name : 'PythonConversionTest',
	#superclass : 'TestCase',
	#category : 'Zag-FromPython-Tests-Tests',
	#package : 'Zag-FromPython-Tests',
	#tag : 'Tests'
}

{ #category : 'tests - helpers' }
PythonConversionTest >> assertExpression: source convertsTo: tree [
	"Asserts the provided Python code converts to the provided AST."
	"Puts the provided AST in a main method."
	| expected actual |
	expected := ASMethodNode selector: ZagTSNode mainMethodSelector body: {tree}.
	actual := ZagTSNode pythonToZagAST: source.
	self assert: actual equals: expected.
]

{ #category : 'tests - helpers' }
PythonConversionTest >> assertExpression: source convertsTo: tree withLocals: locals [
	"Asserts the provided Python code converts to the provided AST."
	"Puts the provided AST in a main method."
	| expected actual |
	expected := ASMethodNode selector: ZagTSNode mainMethodSelector locals: (locals collect: [:each | ASRef variable: each]) body: {tree}.
	actual := ZagTSNode pythonToZagAST: source.
	self assert: actual equals: expected.
]

{ #category : 'tests - helpers' }
PythonConversionTest >> assertExpression: source convertsToAnyOf: trees [
	"Asserts the provided Python code converts to any of the provided possibilities."
	"Puts the provided AST in a main method."
	| expecteds actual |
	expecteds := trees collect: [ :tree | ASMethodNode selector: ZagTSNode mainMethodSelector body: {tree} ].
	actual := ZagTSNode pythonToZagAST: source.
	self assert: (expecteds includes: actual).
]

{ #category : 'running' }
PythonConversionTest >> setUp [
	super setUp.
	"Put here a common initialization logic for tests"

	"Reset the ZagTSConverter dictionary, in case I added new converters."
	ZagTSConverter initialize.
]

{ #category : 'tests - operators' }
PythonConversionTest >> testAddition [
	"Ensure an addition expression can be converted to Zag properly."
	| expected source |
	source := 'a + b'.
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #+,
		args: {ASRef variable: #b}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - literals' }
PythonConversionTest >> testAdvancedFormattedStrings [
	| source expected |
	source := 'f"The number is {n!a:.2f}."'.
	expected := {
		ASLiteral literal: 'The number is '.
		ASSend target: (ASRef variable: #PythonStringFormatter) selector: #fromString:conversionType:format:
			args: { ASLiteral literal: '.2f'. ASLiteral literal: #ascii. ASRef variable: #n }.
		ASLiteral literal: '.'
	} reduceLeft: [ :accum :each | ASSend target: accum selector: #, args: { each } ].
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - operators' }
PythonConversionTest >> testAndOrOperator [
	"Ensure an 'and' expression can be converted to Zag properly."
	| expected source |
	source := 'a and b or c'. "= (a and b) or c"
	expected := ASSend
		target: (ASSend
			target: (ASRef variable: #a)
			selector: #pythonAnd:
			args: {ASBlockNode
				arguments: #() locals: #() body: { ASRef variable: #b }})
		selector: #pythonOr:
		args: {ASBlockNode
			arguments: #() locals: #() body: { ASRef variable: #c }}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests' }
PythonConversionTest >> testArrayAccess [
	"Ensures an array access (i.e. array[index]) translates properly."
	| expected |
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASRef variable: #b }.
	self assertExpression: 'a[b]' convertsTo: expected.
]

{ #category : 'tests - assignment' }
PythonConversionTest >> testArrayAssign [
	"Ensure an assignment expression can be converted to Zag properly."
	| expected source |
	source := 'a[b] = c'.
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:put:
		args: { ASRef variable: #b . ASRef variable: #c }.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - assignment' }
PythonConversionTest >> testArrayAssignPlus [
	"Ensure an augmented assignment expression (+=) can be converted to Zag properly."
	| expected source |
	source := 'a[b] += c'.
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:put:
		args: { ASRef variable: #b . ASSend
			target: (ASSend
				target: (ASRef variable: #a)
				selector: #zwAt:
				args: { ASRef variable: #b }
			)
			selector: #+,
			args: { ASRef variable: #c }
		}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - assignment' }
PythonConversionTest >> testArrayAssignRS [
	"Ensure a special case augmented assignment expression (>>=) can be converted to Zag properly."
	| expected source |
	source := 'a[b] >>= c'.
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:put:
		args: { ASRef variable: #b . ASSend
			target: (ASSend
				target: (ASRef variable: #a)
				selector: #zwAt:
				args: { ASRef variable: #b }
			)
			selector: #bitShift:
			args: { ASSend target: (ASRef variable: #c) selector: #negated args: #() }
		}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - literals' }
PythonConversionTest >> testArrayLiteralNode [
	"Tests converting array/list literals"
	self assertExpression: '[a, b, c]' convertsTo: (ASSend target: (ASArray statements: {
		ASRef variable: #a . ASRef variable: #b . ASRef variable: #c }) selector: #asOrderedCollection) 
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testAssert [
	"Tests that basic assert statements can be translated properly."
	self
		assertExpression: 'assert a == b'
		convertsTo: (ASSend target: (
			ASBlockNode locals: #() body: {
				ASSend target: (ASRef variable: #a) selector: #= args: { ASRef variable: #b } })
			selector: #assert)
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testAssertDescription [
	"Tests that assert statements with a description can be translated properly."
	self
		assertExpression: 'assert a == b, "test error message"'
		convertsTo: (ASSend target: (
			ASBlockNode locals: #() body: {
				ASSend target: (ASRef variable: #a) selector: #= args: { ASRef variable: #b } })
			selector: #assertWithDescription: args: { ASLiteral literal: 'test error message' })
]

{ #category : 'tests - assignment' }
PythonConversionTest >> testAssign [
	"Ensure an assignment expression can be converted to Zag properly."
	| expected source |
	source := 'a = b'.
	expected := ASAssign
		variable: (ASRef variable: #a)
		expression: (ASRef variable: #b).
	self assertExpression: source convertsTo: expected withLocals: #(#a).
]

{ #category : 'tests - assignment' }
PythonConversionTest >> testAssignPlus [
	"Ensure an augmented assignment expression (+=) can be converted to Zag properly."
	| expected source |
	source := 'a += b'.
	expected := ASAssign
		variable: (ASRef variable: #a)
		expression: (ASSend
			target: (ASRef variable: #a)
			selector: #+,
			args: { ASRef variable: #b }).
	self assertExpression: source convertsTo: expected withLocals: #(#a).
]

{ #category : 'tests - assignment' }
PythonConversionTest >> testAssignRS [
	"Ensure a special case augmented assignment expression (>>=) can be converted to Zag properly."
	| expected source |
	source := 'a >>= b'.
	expected := ASAssign
		variable: (ASRef variable: #a)
		expression: (ASSend
			target: (ASRef variable: #a)
			selector: #bitShift:
			args: { ASSend target: (ASRef variable: #b) selector: #negated args: #() }).
	self assertExpression: source convertsTo: expected withLocals: #(#a).
]

{ #category : 'tests - operators' }
PythonConversionTest >> testAttribute [
	"Tests that attribute references like 'a.b' translate."
	self assertExpression: 'a.b' convertsTo: (ASSend target: (ASRef variable: #a) selector: #b).
]

{ #category : 'tests - literals' }
PythonConversionTest >> testBasicFormattedStrings [
	| source expected |
	source := 'f"Hello {name}!"'.
	expected := {
		ASLiteral literal: 'Hello '.
		ASSend target: (ASRef variable: #name) selector: #asString.
		ASLiteral literal: '!'
	} reduceLeft: [ :accum :each | ASSend target: accum selector: #, args: { each } ].
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testBasicIf [
	"Tests converting an if statement without any elif or else blocks."
	| source expected |
	source := 'if condition:
	x = 0'.
	expected := ASSend
		target: (ASSend target: (ASRef variable: #condition) selector: #asPythonBoolean)
		selector: #ifTrue: args: {
		ASBlockNode arguments: #() locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 0)}}.
	self assertExpression: source convertsTo: expected "withLocals: #(#x)".
]

{ #category : 'tests - operators' }
PythonConversionTest >> testBasicSlice [
	"Test converting a basic slice operation"
	self assertExpression: 'a[b:c]' convertsTo: (ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASSend target: (ASRef variable: #b) selector: #toExclusive: args: { ASRef variable: #c } } 
	)
]

{ #category : 'tests - literals' }
PythonConversionTest >> testBasicStringEscapes [
	"Test that string literals with escapes are converted properly."
	{
		'hello' -> 'hello'.
		'\"hello\"' -> '"hello"'.
		'skip\
newline' -> 'skipnewline'.
		'tab:\t,newline:\n' -> ('tab:',Character tab asString,',newline:',Character lf asString)
	} asDictionary keysAndValuesDo: [ :k :v |
		self assertExpression: '"',k,'"' convertsTo: (ASLiteral literal: v) ]
]

{ #category : 'tests - operators' }
PythonConversionTest >> testBitShiftLeft [
	"Ensure a left bit shift expression can be converted to Zag properly."
	| expected source |
	source := 'a << b'.
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #bitShift:
		args: {ASRef variable: #b}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - operators' }
PythonConversionTest >> testBitShiftRight [
	"Ensure a right bit shift expression can be converted to Zag properly.  Included because it has unique semantics compared to left shift."
	| expected source |
	source := 'a >> b'.
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #bitShift:
		args: {ASSend
			target: (ASRef variable: #b)
			selector: #negated
			args: #()}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - literals' }
PythonConversionTest >> testBooleanNodes [
	"Test that the true and false literals convert properly."
	self assertExpression: 'True' convertsTo: (ASLiteral literal: true).
	self assertExpression: 'False' convertsTo: (ASLiteral literal: false).
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testBreak [
	self assertExpression: 'break' convertsTo: (
		ASSend target: (ASRef variable: ZagTSBreakContinueConverter breakableBlockClosureName) selector: #break)
]

{ #category : 'tests - functions' }
PythonConversionTest >> testBytearrayCall [
	"Ensures bytearray() converts properly."
	self assertExpression: 'bytearray(10)' convertsTo: (
		ASSend target: (ASRef variable: #ByteArray) selector: #fromNumberOrString: args: {
			ASLiteral literal: 10 }).
]

{ #category : 'tests - literals' }
PythonConversionTest >> testBytesLiteral [
	"Tests that bytes literals convert to asByteArray sends."
	| ast |
	ast := ASSend target: (
		ASSend target: (ASLiteral literal: 'hello') selector: #asByteArray args: #()
	) selector: #immutableView args: #().
	self assertExpression: 'b"hello"' convertsTo: ast.
	self assertExpression: 'br"hello"' convertsTo: ast.
	self assertExpression: 'rb"hello"' convertsTo: ast.
]

{ #category : 'tests' }
PythonConversionTest >> testComment [
	"Test converting a comment to Zag."
	self assertExpression: '# test comment' convertsTo: (ASComment text: 'test comment')
]

{ #category : 'tests - comparison & membership operators' }
PythonConversionTest >> testComparison [
	"Ensure a comparison expression can be converted to Zag properly."
	| expected source |
	source := 'a > b'.
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #>
		args: {ASRef variable: #b}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - literals' }
PythonConversionTest >> testComplexNumberNode [
	"Tests that complex literals convert properly."
	self assertExpression: '10j' convertsTo: (ASSend target: (ASLiteral literal: 10) selector: #i).

	self assertExpression: '1j' convertsTo: (ASSend target: (ASLiteral literal: 1) selector: #i).
	self assertExpression: '0j' convertsTo: (ASSend target: (ASLiteral literal: 0) selector: #i).
	self assertExpression: '0.5j' convertsTo: (ASSend target: (ASLiteral literal: 0.5) selector: #i).
]

{ #category : 'tests - literals' }
PythonConversionTest >> testConcatenatedStringLiterals [
	"Test that concatenated string literals can be printed."
	self assertExpression: '"a" "b" "c" "d"' convertsTo: (ASSend target: (
		ASSend target: (
			ASSend target: (ASLiteral literal: 'a') selector: #, args: { ASLiteral literal: 'b' }
		) selector: #, args: { ASLiteral literal: 'c' })
		selector: #, args: { ASLiteral literal: 'd' })
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testContinue [
	self assertExpression: 'continue' convertsTo: (
		ASSend target: (ASRef variable: ZagTSBreakContinueConverter breakableBlockClosureName) selector: #continue)
]

{ #category : 'tests - functions' }
PythonConversionTest >> testCustomCallArgAndSplat [
	| source expected |
	source := 'a(b, *c)'.
	expected := ASSend target: (ASRef variable: #a) selector: #valueWithArguments: args: {
		ASSend target: (ASArray statements: { ASRef variable: #b }) selector: #, args: { ASRef variable: #c } }.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - functions' }
PythonConversionTest >> testCustomCallLarge [
	| source expected |
	source := 'a(b, c, d, e, f, g)'.
	expected := ASSend target: (ASRef variable: #a) selector: #valueWithArguments: args: {
		ASArray statements: (#(#b #c #d #e #f #g) collect: [ :v | ASRef variable: v ])}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - functions' }
PythonConversionTest >> testCustomCallSmall [
	| source expected |
	source := 'a(b, c)'.
	expected := ASSend target: (ASRef variable: #a) selector: #value:value: args: {
		ASRef variable: #b. ASRef variable: #c }.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - functions' }
PythonConversionTest >> testCustomCallSplat [
	| source expected |
	source := 'a(*b)'.
	expected := ASSend target: (ASRef variable: #a) selector: #valueWithArguments: args: {
		ASRef variable: #b }.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - functions' }
PythonConversionTest >> testCustomFunction [
	| source expected n math |
	source := 'def triangular(n):
	return n * (n + 1) / 2'.
	n := ASRef variable: #n.
	math := ASSend target: (ASSend target: n selector: #* args: {
		ASSend target: n selector: #+, args: { ASLiteral literal: 1 }
	}) selector: #/ args: { ASLiteral literal: 2 }.
	expected := ASAssign variable: (ASRef variable: #triangular) expression: (
		ASBlockNode arguments: { n } locals: #() body: { ASSend target: (
			ASBlockNode arguments: { ASRef variable: ZagTSFunctionConverter returnParameterName } locals: #() body: {
			ASSend
				target: (ASRef variable: ZagTSFunctionConverter returnParameterName )
				selector: #value:
				args: { math }
	}) selector: #valueWithReturn}).
	self assertExpression: source convertsTo: expected withLocals: #(#triangular).
]

{ #category : 'tests - assignment' }
PythonConversionTest >> testDeleteSlice [
	"tests using the del statement on slices"
	self assertExpression: 'del a[b:c:d]' convertsTo: (
		ASSend target: (ASRef variable: #a) selector: #zwRemoveAt: args: { ASSend
			target: (ASRef variable: #b)
			selector: #toExclusive:by:
			args: (#(#c #d) collect: [ :s | ASRef variable: s ]) })
]

{ #category : 'tests - assignment' }
PythonConversionTest >> testDeleteSubscript [
	"tests using the del statement on collections"
	self assertExpression: 'del a[b]' convertsTo: (
		ASSend target: (ASRef variable: #a) selector: #zwRemoveAt: args: { ASRef variable: #b })
]

{ #category : 'tests - literals' }
PythonConversionTest >> testDictionaryLiteralNode [
	self assertExpression: '{"a": b}' convertsTo: (
		ASSend
			target: (ASArray statements: {
				ASSend target: (ASLiteral literal: 'a') selector: #-> args: { ASRef variable: #b }
			})
			selector: #asDictionary
	)
]

{ #category : 'tests - literals' }
PythonConversionTest >> testEllipsisNode [
	self assertExpression: 'Ellipsis' convertsTo: (ASLiteral literal: Ellipsis).
]

{ #category : 'tests - comparison & membership operators' }
PythonConversionTest >> testEquals [
	"Ensure an == expression can be converted to Zag properly."
	| expected source |
	source := 'a == b'.
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #=
		args: {ASRef variable: #b}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - full programs' }
PythonConversionTest >> testFToC [
	"Test converting a fahrenheit-to-celsius converter"
	| source expected actual |
	source := 'tempF = float(input("Input temp in F: "))
tempC = (tempF - 32) / 1.8
print(tempC)'.
	expected := ASMethodNode selector: #main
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
	actual := ZagTSNode pythonToZagAST: source.
	self assert: actual equals: expected.
]

{ #category : 'tests - literals' }
PythonConversionTest >> testFloatNode [
	"Ensure a float literal can be converted to Zag properly."
	self assertExpression: '2.0' convertsTo: (ASLiteral literal: 2.0).
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testFor [
	"Tests converting a basic for loop."
	| source expected |
	source := 'for i in c:
	sum += i'.
	expected := ASSend target: (ASRef variable: #c) selector: #doWithBreak: args: {
		ASBlockNode arguments: { ASRef variable: #i } locals: #() body: {
			ASAssign variable: (ASRef variable: #sum) expression: (
				ASSend target: (ASRef variable: #sum) selector: #+, args: { ASRef variable: #i })}}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testForPass [
	"Tests converting a basic for loop."
	| source expected |
	source := 'for i in c:
	pass'.
	expected := ASSend target: (ASRef variable: #c) selector: #doWithBreak: args: {
		ASBlockNode arguments: { ASRef variable: #i } locals: #() body: {}}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - full programs' }
PythonConversionTest >> testGuessingGame [
	"Tests converting a simple guessing game program."
	"This is only partially implemented so far."
	| source expected actual |
	source := 'secret = 42
guess = -1
guesses = 7
while guess != secret and guesses > 0:
	guess = int(input("Enter guess: "))
	guesses -= 1'.
	expected := ASMethodNode selector: #main arguments: #() locals: {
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
		}) selector: #whileTrueWithBreak: args: { ASBlockNode arguments: #() locals: #() body: {
			ASAssign variable: (ASRef variable: #guess) expression: (
				ASSend target: (
					ASSend target: (ASSend target: (ASRef variable: #UIManager) selector: #default args: #())
						selector: #request: args: { ASLiteral literal: 'Enter guess: ' }) selector: #asInteger).
			ASAssign variable: (ASRef variable: #guesses) expression: (
				ASSend target: (ASRef variable: #guesses) selector: #- args: { ASLiteral literal: 1 }
			)
		}}
	}.
	actual := ZagTSNode pythonToZagAST: source.
	self assert: actual equals: expected.
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testIfElif [
	"Tests converting an if statement with an elif block."
	| source expected |
	source := 'if condition1:
	x = 0
elif condition2 == condition3:
	x = 1'.
	expected := ASSend target: (ASArray statements: {
		ASSend target: (ASSend target: (ASRef variable: #condition1) selector: #asPythonBoolean) selector: #-> args: {
			ASBlockNode arguments: #() locals: #() body: {
				ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 0)}}.
		ASSend target: (ASSend target: (ASSend target: (ASRef variable: #condition2) selector: #= args: {ASRef variable: #condition3}) selector: #asPythonBoolean) selector: #-> args: {
			ASBlockNode arguments: #() locals: #() body: {
				ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1)}}
	}) selector: #switch.
	self assertExpression: source convertsTo: expected "withLocals: #(#x)".
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testIfElifElse [
	"Tests converting an if statement with an elif and else block."
	| source expected |
	source := 'if condition1:
	x = 0
elif condition2 == condition3:
	x = 1
else:
	x = 2'.
	expected := ASSend target: (ASArray statements: {
		ASSend target: (ASSend target: (ASRef variable: #condition1) selector: #asPythonBoolean) selector: #-> args: {
			ASBlockNode arguments: #() locals: #() body: {
				ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 0)}}.
		ASSend target: (ASSend target: (ASSend target: (ASRef variable: #condition2) selector: #= args: {ASRef variable: #condition3}) selector: #asPythonBoolean) selector: #-> args: {
			ASBlockNode arguments: #() locals: #() body: {
				ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1)}}.
		ASSend target: (ASLiteral literal: true) selector: #-> args: {
			ASBlockNode arguments: #() locals: #() body: {
				ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 2)}}
	}) selector: #switch.
	self assertExpression: source convertsTo: expected "withLocals: #(#x)".
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testIfElse [
	"Tests converting an if statement with an else block."
	| source expected |
	source := 'if condition:
	x = 0
else:
	x = 1'.
	expected := ASSend
		target: (ASSend target: (ASRef variable: #condition) selector: #asPythonBoolean)
		selector: #ifTrue:ifFalse: args: {
		ASBlockNode arguments: #() locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 0)}.
		ASBlockNode arguments: #() locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1)}}.
	self assertExpression: source convertsTo: expected "withLocals: #(#x)".
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testIfExpression [
	self assertExpression: 'a if c else b' convertsTo: (
		ASSend target: (ASRef variable: #c) selector: #ifTrue:ifFalse: args: {
			ASBlockNode locals: #() body: { ASRef variable: #a }.
			ASBlockNode locals: #() body: { ASRef variable: #b }
		}).
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testIfPass [
	"Tests converting an if statement without any elif or else blocks."
	| source expected |
	source := 'if condition:
	pass'.
	expected := ASSend
		target: (ASSend target: (ASRef variable: #condition) selector: #asPythonBoolean)
		selector: #ifTrue: args: { ASBlockNode locals: #() body: {} }.
	self assertExpression: source convertsTo: expected "withLocals: #(#x)".
]

{ #category : 'tests - comparison & membership operators' }
PythonConversionTest >> testIn [
	"Ensure a 'in' expression can be converted to Zag properly."
	| expected source |
	source := 'a in b'.
	expected := ASSend
		target: (ASRef variable: #b)
		selector: #includes:
		args: {ASRef variable: #a}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - functions' }
PythonConversionTest >> testInputCall [
	| source expected |
	source := 'input(a)'.
	expected := ASSend
		target: (ASSend target: (ASRef variable: #UIManager) selector: #default args: #())
		selector: #request:
		args: { ASRef variable: #a }.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - literals' }
PythonConversionTest >> testIntegerNode [
	"Ensure an integer literal can be converted to Zag properly."
	self assertExpression: '2' convertsTo: (ASLiteral literal: 2).
]

{ #category : 'tests - literals' }
PythonConversionTest >> testInvalidBytesLiteral [
	"Ensure that bytes literals with non-byte characters raise an error."
	self should: [ ZagTSNode pythonToZagAST: 'b"\u1234"' ] raise: Error
]

{ #category : 'tests - full programs' }
PythonConversionTest >> testInvalidProgram [
	"Test that parsing an invalid program raises an error."
	| invalidSource |
	invalidSource := 'a b'.
	self should: [ ZagTSNode pythonToZagAST: invalidSource ] raise: Error.
]

{ #category : 'tests - comparison & membership operators' }
PythonConversionTest >> testIs [
	"Ensure an 'is' expression can be converted to Zag properly."
	| expected source |
	source := 'a is b'.
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #==
		args: {ASRef variable: #b}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - comparison & membership operators' }
PythonConversionTest >> testIsNot [
	"Ensure an 'is not' expression can be converted to Zag properly.  Separate because it is a two-word operator."
	| expected source |
	source := 'a is not b'.
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #~~
		args: {ASRef variable: #b}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - functions' }
PythonConversionTest >> testLambda0Arg [
	| source expected |
	source := 'lambda: 1'.
	expected := ASBlockNode
		arguments: #()
		locals: #()
		body: { ASLiteral literal: 1 }.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - functions' }
PythonConversionTest >> testLambda1Arg [
	| source expected |
	source := 'lambda x: x + 1'.
	expected := ASBlockNode
		arguments: { ASRef variable: #x }
		locals: #()
		body: { ASSend target: (ASRef variable: #x) selector: #+, args: { ASLiteral literal: 1 }}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - functions' }
PythonConversionTest >> testLambda2Arg [
	| source expected |
	source := 'lambda a, b: a * b'.
	expected := ASBlockNode
		arguments: { (ASRef variable: #a) . (ASRef variable: #b) }
		locals: #()
		body: { ASSend target: (ASRef variable: #a) selector: #* args: { ASRef variable: #b }}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - operators' }
PythonConversionTest >> testMultiArrayAccess [
	"Test converting a slice operation with multiple arguments"
	self assertExpression: 'a[1:2, 3]' convertsTo: (ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASArray statements: {
			ASSend target: (ASLiteral literal: 1) selector: #toExclusive: args: { ASLiteral literal: 2 }.
			ASLiteral literal: 3
		} })
]

{ #category : 'tests - operators' }
PythonConversionTest >> testMultiOperators [
	"Ensure an expression with multiple operators can be converted to Zag properly."
	| expected source |
	source := 'a + b * c'.
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #+,
		args: {ASSend
			target: (ASRef variable: #b)
			selector: #*
			args: {ASRef variable: #c}}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - literals' }
PythonConversionTest >> testMultilineStringNode [
	"Ensure a string literal can be converted to Zag properly."
	self assertExpression: '"""test
multi-line
string"""' convertsTo: (ASLiteral literal: 'test
multi-line
string').
]

{ #category : 'tests - literals' }
PythonConversionTest >> testNamedEscape [
	self assertExpression: '"\N{LATIN CAPITAL LETTER A}"' convertsTo: (ASLiteral literal: 'A').
	self assertExpression: '"\N{MULTIPLICATION SIGN}"' convertsTo: (ASLiteral literal: '×').
]

{ #category : 'tests - operators' }
PythonConversionTest >> testNegation [
	"Ensure an addition expression can be converted to Zag properly."
	| expected source |
	source := '-a'.
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #negated
		args: #().
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - literals' }
PythonConversionTest >> testNoneNode [
	self assertExpression: 'None' convertsTo: (ASLiteral literal: nil).
]

{ #category : 'tests - literals' }
PythonConversionTest >> testNotImplementedNode [
	self assertExpression: 'NotImplemented' convertsTo: (ASLiteral literal: NotImplemented).
]

{ #category : 'tests - comparison & membership operators' }
PythonConversionTest >> testNotIn [
	"Ensure a 'not in' expression can be converted to Zag properly.  Included because it has distinct semantics from 'is' and is one operator of two words."
	| expected source |
	source := 'a not in b'.
	expected := ASSend
		target: (ASSend
			target: (ASRef variable: #b)
			selector: #includes:
			args: {ASRef variable: #a})
		selector: #not args: {}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - operators' }
PythonConversionTest >> testNotOperator [
	"Ensure a 'not' expression can be converted properly."
	| expected source |
	source := 'not a'.
	expected := ASSend target: (ASRef variable: #a) selector: #pythonNot args: #().
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - literals' }
PythonConversionTest >> testNumericStringEscapes [
	"Tests the octal and hexadecimal escapes."
	self assertExpression: '"\062\053\062\075\064"' convertsTo: (ASLiteral literal: '2+2=4').
	self assertExpression: '"\x32\x2B\x32\x3D\x34"' convertsTo: (ASLiteral literal: '2+2=4').
	self assertExpression: '"\u26A7"' convertsTo: (ASLiteral literal: '⚧').
	self assertExpression: '"\U0001F60A"' convertsTo: (ASLiteral literal: '😊').
]

{ #category : 'tests - operators' }
PythonConversionTest >> testPowers [
	"Ensure an exponent can be converted to Zag properly."
	| expected source |
	source := 'a ** b'.
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #raisedTo:
		args: {ASRef variable: #b}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - functions' }
PythonConversionTest >> testPrintCall [
	| source expected |
	source := 'print(a)'.
	expected := ASCascade target: (ASRef variable: #Transcript) sends: {
		ASSend selector: #show: args: { ASRef variable: #a } .
		ASSend selector: #cr args: #().
	}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testRaise [
	self assertExpression: 'raise x' convertsTo: (
		ASSend target: (ASRef variable: #x) selector: #signal)
]

{ #category : 'tests - functions' }
PythonConversionTest >> testRangeCall1Arg [
	| source expected |
	source := 'range(b)'.
	expected := ASSend
		target: (ASLiteral literal: 0)
		selector: #toExclusive:
		args: { ASRef variable: #b }.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - functions' }
PythonConversionTest >> testRangeCall2Arg [
	| source expected |
	source := 'range(a, b)'.
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #toExclusive:
		args: { ASRef variable: #b }.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - functions' }
PythonConversionTest >> testRangeCall3Arg [
	| source expected |
	source := 'range(a, b, c)'.
	expected := ASSend
		target: (ASRef variable: #a)
		selector: #toExclusive:by:
		args: { ASRef variable: #b . ASRef variable: #c }.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - literals' }
PythonConversionTest >> testRawStrings [
	"Ensures that escapes in raw strings are not parsed."
	self assertExpression: 'r"\''"' convertsTo: (ASLiteral literal: '\''')
]

{ #category : 'tests - literals' }
PythonConversionTest >> testSetFromListLiteral [
	"Tests that set literals and the set() call both produce Smalltalk set literals."
	| expecteds |
	expecteds := { #(1 2 3) . #(1 3 2) . #(2 1 3) . #(2 3 1) . #(3 1 2) . #(3 2 1)}
		collect: [ :list | | statements |
			statements := list collect: [ :each | ASLiteral literal: each ] as: ASArray.
			ASSend target: (ASSend target: statements selector: #asOrderedCollection) selector: #asSet ].
	self assertExpression: 'set([1, 2, 3])' convertsToAnyOf: expecteds.
]

{ #category : 'tests - literals' }
PythonConversionTest >> testSetLiteralNode [
	"Tests that set literals and the set() call both produce Smalltalk set literals."
	| expecteds |
	expecteds := { #(1 2 3) . #(1 3 2) . #(2 1 3) . #(2 3 1) . #(3 1 2) . #(3 2 1)}
		collect: [ :list | | statements |
			statements := list collect: [ :each | ASLiteral literal: each ] as: ASArray.
			ASSend target: statements selector: #asSet ].
	self assertExpression: '{1, 2, 3}' convertsToAnyOf: expecteds.
]

{ #category : 'tests - operators' }
PythonConversionTest >> testSingleTupleArrayAccess [
	"Test converting a slice operation with a single-element tuple argument"
	self assertExpression: 'a[1:2,]' convertsTo: (ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASArray statements: {
			ASSend target: (ASLiteral literal: 1) selector: #toExclusive: args: { ASLiteral literal: 2 }
		} })
]

{ #category : 'tests - operators' }
PythonConversionTest >> testSliceEmpty [
	"Test converting an empty slice operation"
	self assertExpression: 'a[:]' convertsTo: (ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASSend target: (ASLiteral literal: 0) selector: #toExclusive: args: { ASLiteral literal: nil } } 
	)
]

{ #category : 'tests - operators' }
PythonConversionTest >> testSliceNoEnd [
	"Test converting a slice operation with a missing end"
	self assertExpression: 'a[b:]' convertsTo: (ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASSend target: (ASRef variable: #b) selector: #toExclusive: args: { ASLiteral literal: nil } } 
	)
]

{ #category : 'tests - operators' }
PythonConversionTest >> testSliceNoStart [
	"Test converting a slice operation with no start"
	self assertExpression: 'a[:c]' convertsTo: (ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASSend target: (ASLiteral literal: 0) selector: #toExclusive: args: { ASRef variable: #c } } 
	)
]

{ #category : 'tests - operators' }
PythonConversionTest >> testSliceStep [
	"Test converting a slice operation with a step"
	self assertExpression: 'a[1:2:3]' convertsTo: (ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASSend
			target: (ASLiteral literal: 1)
			selector: #toExclusive:by:
			args: (#(2 3) collect: [ :v | ASLiteral literal: v ]) } 
	)
]

{ #category : 'tests - operators' }
PythonConversionTest >> testSplatArrayAccess [
	"Test converting an array access with a splat"
	self assertExpression: 'a[*b, c]' convertsTo: (ASSend
		target: (ASRef variable: #a)
		selector: #zwAt:
		args: { ASCascade target: (ASSend target: (ASRef variable: #OrderedCollection) selector: #new) sends: {
			ASSend selector: #addAll: args: { ASRef variable: #b }.
			ASSend selector: #add: args: { ASRef variable: #c }.
			ASSend selector: #yourself args: #()
		} asOrderedCollection })
]

{ #category : 'tests - literals' }
PythonConversionTest >> testStringNode [
	"Ensure a string literal can be converted to Zag properly."
	self assertExpression: '"a"' convertsTo: (ASLiteral literal: 'a').
]

{ #category : 'tests - literals' }
PythonConversionTest >> testStringType [
	{
		'' -> #(). 'u' -> #().
		'b' -> #(#Bytes). 'br' -> #(#Bytes #Raw). 'rb' -> #(#Bytes #Raw).
		'f' -> #(#Formatted). 'fr' -> #(#Formatted #Raw). 'rf' -> #(#Formatted #Raw).
		't' -> #(#Template). 'tr' -> #(#Template #Raw). 'rt' -> #(#Template #Raw).
	} asDictionary keysAndValuesDo: [ :k :v |
		self assert: (ZagTSStringConverter stringType: k) equals: v asSet ].
]

{ #category : 'tests - literals' }
PythonConversionTest >> testStringTypeErrors [
	#('a' '"hello"' 'invalid' 'ft' 'fb' 'tb')
		do: [ :each | self should: [ ZagTSStringConverter stringType: each ] raise: Error ].
]

{ #category : 'tests - literals' }
PythonConversionTest >> testTemplateFormattedStrings [
	| source expected |
	source := 't"The number is {n!a:.2f}."'.
	expected := ASSend target: (ASRef variable: #PythonStringTemplate) selector: #parts: args: {
		ASArray statements: {
			ASLiteral literal: 'The number is '.
			ASSend target: (ASRef variable: #PythonStringInterpolation) selector: #value:sourcePart: 
				args: { ASRef variable: #n. ASLiteral literal: 'n!a:.2f' }.
			ASLiteral literal: '.' }}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testTryExcept [
	self assertExpression: 'try:
	x = 1
except:
	x = 2' convertsTo: (ASSend
		target: (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1)
		}) selector: #onErrorDo: 
		args: { (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 2)
		}) })
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testTryExceptAs [
	self assertExpression: 'try:
	x = 1
except Exception as e:
	x = 2' convertsTo: (ASSend
		target: (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1)
		}) selector: #on:do:
		args: { ASLiteral literal: Error. ASBlockNode arguments: { ASRef variable: #e } locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 2)
		} })
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testTryExceptAsElse [
	self assertExpression: 'try:
	x = 1
except Exception as e:
	x = 2
else:
	x = 3' convertsTo: (ASSend
		target: (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1)
		}) selector: #on:do:else:
		args: { ASLiteral literal: Error. ASBlockNode arguments: { ASRef variable: #e } locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 2)
		}. ASBlockNode arguments: #() locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 3)
		} })
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testTryExceptElse [
	self assertExpression: 'try:
	x = 1
except:
	x = 2
else:
	x = 3' convertsTo: (ASSend
		target: (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1)
		}) selector: #onErrorDo:else:
		args: { ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 2)
		}. ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 3)
		}})
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testTryExceptFinally [
	self assertExpression: 'try:
	x = 1
except:
	x = 2
finally:
	x = 3' convertsTo: (ASSend target: (ASSend
		target: (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1)
		}) selector: #onErrorDo: 
		args: { (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 2)
		}) }) selector: #ensure: args: { ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 3)
		} })
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testTryFinally [
	self assertExpression: 'try:
	x = 1
finally:
	x = 2' convertsTo: (ASSend
		target: (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1)
		}) selector: #ensure: 
		args: { (ASBlockNode locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 2)
		}) })
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testTryMultipleExcept [
	| source expected assign exceptionRef switchPart |
	source := 'try:
	x = 1
except Exception as e:
	x = 2
except ArithmeticError as e:
	x = 3'.
	assign := [ :val | ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: val) ].
	exceptionRef := ASRef variable: ZagTSTryConverter exceptSwitchVariableName.
	switchPart := [ :class :val | ASSend
		target: (ASSend target: exceptionRef selector: #isKindOf: args: { ASLiteral literal: class })
		selector: #->
		args: { ASBlockNode arguments: { ASRef variable: #e } locals: #() body: { assign value: val }} ].
	expected := ASSend target: (
		ASBlockNode locals: #() body: { assign value: 1 }
	) selector: #on:do: args: { ASLiteral literal: Exception. ASBlockNode arguments: { exceptionRef } locals: #() body: { 
		ASSend target: (ASArray statements: {
			switchPart value: Error value: 2.
			switchPart value: ArithmeticError value: 3.
		}) selector: #switch
	} }.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - literals' }
PythonConversionTest >> testTupleLiteralNode [
	"Tests converting tuple literals"
	self assertExpression: '(a, b, c)' convertsTo: (ASSend target: (ASArray statements: {
		ASRef variable: #a . ASRef variable: #b . ASRef variable: #c }) selector: #immutableView)
]

{ #category : 'tests' }
PythonConversionTest >> testVariableNode [
	"Ensure a variable can be converted to Zag properly."
	| expected source |
	source := 'a'.
	expected := ASRef variable: #a.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - assignment' }
PythonConversionTest >> testWalrus [
	"Ensure a := expression can be converted to Zag properly."
	| expected source |
	source := 'a := b'.
	expected := ASAssign
		variable: (ASRef variable: #a)
		expression: (ASRef variable: #b).
	self assertExpression: source convertsTo: expected withLocals: #(#a).
]

{ #category : 'tests - assignment' }
PythonConversionTest >> testWalrusCapture [
	"Ensure capturing the value of a := expression can be converted to Zag properly."
	| expected source |
	source := 'a := (b := c)'.
	expected := ASAssign
		variable: (ASRef variable: #a)
		expression: (ASAssign
			variable: (ASRef variable: #b)
			expression: (ASRef variable: #c)).
	self assertExpression: source convertsTo: expected withLocals: #(#a).
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testWhile [
	"Tests converting a simple while loop."
	| source expected |
	source := 'while x > 0:
	x -= 3'.
	expected := ASSend target: (ASBlockNode arguments: #() locals: #() body: {
		ASSend target: (ASRef variable: #x) selector: #> args: { ASLiteral literal: 0 }
	}) selector: #whileTrueWithBreak: args: { ASBlockNode arguments: #() locals: #() body: {
		ASAssign variable: (ASRef variable: #x) expression: (
			ASSend target: (ASRef variable: #x) selector: #- args: { ASLiteral literal: 3 })}}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testWhilePass [
	"Tests converting a while loop with a pass statement."
	| source expected |
	source := 'while x > 0:
	pass'.
	expected := ASSend target: (ASBlockNode arguments: #() locals: #() body: {
		ASSend target: (ASRef variable: #x) selector: #> args: { ASLiteral literal: 0 }
	}) selector: #whileTrueWithBreak: args: { ASBlockNode arguments: #() locals: #() body: {}}.
	self assertExpression: source convertsTo: expected.
]

{ #category : 'tests - control flow' }
PythonConversionTest >> testWith [
	self assertExpression: 'with a as b:
	x = 1' convertsTo: (ASSend
		target: (ASBlockNode locals: #() body: { ASRef variable: #a })
		selector: #ensureClosesAfter: 
		args: { (ASBlockNode arguments: { ASRef variable: #b } locals: #() body: {
			ASAssign variable: (ASRef variable: #x) expression: (ASLiteral literal: 1)
		}) })
]
