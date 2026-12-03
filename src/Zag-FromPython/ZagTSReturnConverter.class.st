"
I am the ZagTSConverter for Python return statements.
"
Class {
	#name : 'ZagTSReturnConverter',
	#superclass : 'ZagTSConverter',
	#category : 'Zag-FromPython-AST',
	#package : 'Zag-FromPython',
	#tag : 'AST'
}

{ #category : 'class initialization' }
ZagTSReturnConverter class >> putRules: aClass [
	"Add all of my conversion rules to aClass using its at:putRule: message."
	"This message will be called once for each subclass of ZagSendConverter on initialization."
	aClass at: #return_statement putRule: self new
]

{ #category : 'converting' }
ZagTSReturnConverter >> convertToZagAST: aZagTSNode [
	^ASSend
		target: (ASRef variable: ZagTSFunctionConverter returnParameterName)
		selector: #value:
		args: { (aZagTSNode >> 1) asZagASTNode }
]
