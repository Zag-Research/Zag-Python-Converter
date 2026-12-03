"
I am the ZagTSConverter for attribute references (e.g. 'a.b').  I simply translate them into the message send 'a b'.
"
Class {
	#name : 'ZagTSAttributeConverter',
	#superclass : 'ZagTSConverter',
	#category : 'Zag-FromPython-Manifest',
	#package : 'Zag-FromPython',
	#tag : 'Manifest'
}

{ #category : 'class initialization' }
ZagTSAttributeConverter class >> putRules: aClass [
	"Add all of my conversion rules to aClass using its at:putRule: message."
	"This message will be called once for each subclass of ZagSendConverter on initialization."
	aClass at: #attribute putRule: self new
]

{ #category : 'converting' }
ZagTSAttributeConverter >> convertToZagAST: aZagTSNode [
	| selector |
	(aZagTSNode >> 2) tsNodeType = #identifier
		ifFalse: [ self error: 'Attribute references must be identifiers'. ].
	selector := (aZagTSNode >> 2) sourcePart asSymbol.
	^ASSend target: (aZagTSNode >> 1) asZagASTNode selector: selector.
]
