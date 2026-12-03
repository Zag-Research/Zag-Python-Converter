"
I am the ZagTSConverter for function definitions.
"
Class {
	#name : 'ZagTSFunctionConverter',
	#superclass : 'ZagTSConverter',
	#category : 'Zag-FromPython-AST',
	#package : 'Zag-FromPython',
	#tag : 'AST'
}

{ #category : 'class initialization' }
ZagTSFunctionConverter class >> putRules: aClass [
	"Add all of my conversion rules to aClass using its at:putRule: message."
	"This message will be called once for each subclass of ZagSendConverter on initialization."
	aClass at: #function_definition putRule: self new
]

{ #category : 'constants' }
ZagTSFunctionConverter class >> returnParameterName [
	^#return
]

{ #category : 'converting' }
ZagTSFunctionConverter >> convertToZagAST: aZagTSNode [
	| params body |
	params := (aZagTSNode >> 2) children collect: #asZagASTNode.
	body := (aZagTSNode >> 3) asZagASTNode body.
	^ASAssign variable: (aZagTSNode >> 1) asZagASTNode expression: (ASBlockNode
		arguments: params locals: (ZagTSNode computeLocals: body) body: { ASSend target: (ASBlockNode
			arguments: { ASRef variable: self class returnParameterName } locals: #() body: body)
		selector: #valueWithReturn })
]
