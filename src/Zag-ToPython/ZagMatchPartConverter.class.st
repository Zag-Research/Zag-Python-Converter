"
I am the converter for the individual case/guard/run statements that make up matches.

My #parts array is an array of the symbols #case, #cases, #guard or #run, corresponding to what my arguments are.
"
Class {
	#name : 'ZagMatchPartConverter',
	#superclass : 'ZagSendConverter',
	#instVars : [
		'parts'
	],
	#category : 'Zag-ToPython-Converter',
	#package : 'Zag-ToPython',
	#tag : 'Converter'
}

{ #category : 'setting' }
ZagMatchPartConverter class >> putRules: aClass [
	"Add all of my conversion rules to aClass using its at:putRule: message."
	"This message will be called once for each subclass of ZagSendConverter on initialization."
	#(#run: #case:run: #cases:run: #case:guard:run: #cases:guard:run:) do: [ :each | | parts |
		parts := (each asString splitOn: $:) allButLast collect: #asSymbol.
		aClass at: each putRule: (self new parts: parts; yourself).
	]
]

{ #category : 'helpers' }
ZagMatchPartConverter >> outputMatchCollection: aCollection parts: outputParts asVisitor: aVisitor [
	aVisitor resultStream nextPutAll: outputParts first.
	aCollection
		do: [ :each | self visitCasePart: each asVisitor: aVisitor ]
		separatedBy: [ aVisitor resultStream nextPutAll: outputParts second ].
	aVisitor resultStream nextPutAll: outputParts third.
]

{ #category : 'parsing' }
ZagMatchPartConverter >> part: aSymbol of: aSend [
	"Accept a symbol, and return the corresponding part of the provided send, or null if not available."
	"e.g. self part: #guard of: (send with guard b) = b"
	^aSend args at: (self parts indexOf: aSymbol ifAbsent: [ ^nil ])
]

{ #category : 'accessing' }
ZagMatchPartConverter >> parts [

	^ parts
]

{ #category : 'accessing' }
ZagMatchPartConverter >> parts: anObject [

	parts := anObject
]

{ #category : 'visiting' }
ZagMatchPartConverter >> visit: aSend asVisitor: aVisitor [
	"Converts aSend to Python, outputting the code to aVisitor.  You may call its visiting helpers."
	"This method assumes, and will only be called if, aSend's selector is appropriate for this object."
	aVisitor resultStream nextPutAll: 'case '.
	(self parts includes: #case) ifTrue:
		[ self visitCasePart: (self part: #case of: aSend) asVisitor: aVisitor ].
	(self parts includes: #cases) ifTrue:
		[ self visitCasesPart: (self part: #cases of: aSend) statements asVisitor: aVisitor ].
	(self parts includes: #guard) ifTrue:
		[ self visitGuardPart: (self part: #guard of: aSend) asVisitor: aVisitor ].
	(self parts includesAny: #(#case #cases guard))
		ifFalse: [ aVisitor resultStream nextPut: $_ ].
	aVisitor resultStream nextPut: $:; nextPut: Character cr.
	aVisitor visitIndentedBlock: (self part: #run of: aSend).
	aVisitor resultStream skip: -1.
]

{ #category : 'visiting' }
ZagMatchPartConverter >> visitCasePart: aPart asVisitor: aVisitor [
	aPart isASSend ifTrue: [
		aPart selector = #matchVariable
			ifTrue: [ ^aVisitor resultStream nextPutAll: aPart target literal asString ].
		aPart selector = #asDictionary
			ifTrue: [ ^self outputMatchCollection: aPart target statements parts: #('{' ', ' '}') asVisitor: aVisitor ].
		aPart selector = #-> ifTrue: [
			self visitCasePart: aPart target asVisitor: aVisitor.
			aVisitor resultStream nextPutAll: ': '.
			^self visitCasePart: aPart args first asVisitor: aVisitor.
		]
	].
	(aPart isKindOf: ASArray) ifTrue: [ 
		^self outputMatchCollection: aPart statements parts: #('[' ', ' ']') asVisitor: aVisitor
	].
	aVisitor visit: aPart.
]

{ #category : 'visiting' }
ZagMatchPartConverter >> visitCasesPart: aCollection asVisitor: aVisitor [
	aCollection
		do: [ :each | self visitCasePart: each asVisitor: aVisitor ]
		separatedBy: [ aVisitor resultStream nextPutAll: ' | ' ]
]

{ #category : 'visiting' }
ZagMatchPartConverter >> visitGuardPart: aCondition asVisitor: aVisitor [
	aCondition isASBlock ifTrue: [
		aCondition body size > 1 ifTrue: [ self notYetImplemented ].
		^self visitGuardPart: aCondition body first asVisitor: aVisitor.
	].
	aVisitor resultStream nextPutAll: ' if '.
	aVisitor visit: aCondition.
]
