"
I am the ZagTSConverter for function calls.
"
Class {
	#name : 'ZagTSCallConverter',
	#superclass : 'ZagTSConverter',
	#category : 'Zag-FromPython-AST',
	#package : 'Zag-FromPython',
	#tag : 'AST'
}

{ #category : 'constants' }
ZagTSCallConverter class >> maximumDirectArguments [
	"The largest number of arguments a value:*n call can have without argument arrays."
	^4
]

{ #category : 'class initialization' }
ZagTSCallConverter class >> putRules: aClass [
	"Add all of my conversion rules to aClass using its at:putRule: message."
	"This message will be called once for each subclass of ZagSendConverter on initialization."
	aClass at: #call putRule: self new
]

{ #category : 'constants' }
ZagTSCallConverter class >> simpleSelectors [
	"A dictionary of the selectors for direct value:*n calls."
	^{
		0 -> #value.
		1 -> #value:.
		2 -> #value:value:.
		3 -> #value:value:value:.
		4 -> #value:value:value:value:.
	} asDictionary.
]

{ #category : 'converting' }
ZagTSCallConverter >> arrayCallToZagAST: aZagTSNode [
	^ASSend
		target: (aZagTSNode >> 1) asZagASTNode
		selector: #valueWithArguments:
		args: { ASArray statements: ((aZagTSNode >> 2) children collect: #asZagASTNode) }
]

{ #category : 'converting' }
ZagTSCallConverter >> convertToZagAST: aZagTSNode [
	^(ZagTSBuiltinConverter builtinConverterRules includesKey: (aZagTSNode >> 1) sourcePart asSymbol)
		ifTrue: [ ZagTSBuiltinConverter builtinToZagAST: aZagTSNode ]
		ifFalse: [ self customCallToZagAST: aZagTSNode ]
]

{ #category : 'converting' }
ZagTSCallConverter >> customCallToZagAST: aZagTSNode [
	| numArgs |
	numArgs := (aZagTSNode >> 2) childrenCount.
	^(aZagTSNode >> 2 >> numArgs) tsNodeType = #list_splat ifFalse: [
		numArgs <= self class maximumDirectArguments
			ifTrue: [ self simpleCallToZagAST: aZagTSNode ]
			ifFalse: [ self arrayCallToZagAST: aZagTSNode ]
	] ifTrue: [ self splatCallToZagAST: aZagTSNode ].
]

{ #category : 'converting' }
ZagTSCallConverter >> simpleCallToZagAST: aZagTSNode [
	^ASSend
		target: (aZagTSNode >> 1) asZagASTNode
		selector: (self class simpleSelectors at: (aZagTSNode >> 2) childrenCount)
		args: ((aZagTSNode >> 2) children collect: #asZagASTNode)
]

{ #category : 'converting' }
ZagTSCallConverter >> splatCallToZagAST: aZagTSNode [
	| args |
	args := ((aZagTSNode >> 2) children last >> 1) asZagASTNode.
	(aZagTSNode >> 2) childrenCount = 1 ifFalse: [ 
		args := ASSend
			target: (ASArray statements: ((aZagTSNode >> 2) children allButLast collect: #asZagASTNode))
			selector: #, args: { args }
	].
	^ASSend target: (aZagTSNode >> 1) asZagASTNode selector: #valueWithArguments: args: { args }
]
