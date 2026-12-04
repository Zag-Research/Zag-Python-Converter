"
Please describe the package using the class comment of the included manifest class. The manifest class also includes other additional metadata for the package. These meta data are used by other tools such as the SmalllintManifestChecker and the critics Browser
"
Class {
	#name : 'ManifestZagToPython',
	#superclass : 'PackageManifest',
	#category : 'Zag-ToPython-Manifest',
	#package : 'Zag-ToPython',
	#tag : 'Manifest'
}

{ #category : 'code-critics' }
ManifestZagToPython class >> ruleBadMessageRule2V1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMetaclassDefinition #(#'ZagToPythonVisitor class' #ZagToPythonVisitor)) #'2026-06-19T15:11:37.535-05:00') #(#(#RGMethodDefinition #(#ZagToPythonVisitor #visitStatements: #false)) #'2026-06-26T08:34:36.534-05:00') #(#(#RGMethodDefinition #(#ZagToPythonVisitor #visitSend: #false)) #'2026-09-14T12:56:06.885-05:00') #(#(#RGMethodDefinition #(#ZagCollectionConverter #visit:asVisitor: #false)) #'2026-09-15T19:08:43.264-05:00') #(#(#RGMethodDefinition #(#'ZagOperatorConverter class' #needsBrackets:forChild:isTarget: #true)) #'2026-09-16T09:01:08.778-05:00') #(#(#RGMethodDefinition #(#ZagImmutableViewConverter #visit:asVisitor: #false)) #'2026-09-30T11:41:47.048-05:00') #(#(#RGMethodDefinition #(#ZagArrayAccessConverter #visit:asVisitor: #false)) #'2026-10-22T17:37:40.428-05:00') #(#(#RGMethodDefinition #(#'ZagArrayAccessConverter class' #includesSplat: #true)) #'2026-10-23T09:16:39.591-05:00') #(#(#RGPackageDefinition #(#'Zag-ToPython')) #'2026-11-06T13:21:54.015-05:00') )
]

{ #category : 'code-critics' }
ManifestZagToPython class >> ruleEqualsTrueRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#ZagToPythonVisitor #outputFormattedIfElseStatement: #false)) #'2026-06-25T17:39:20.865-05:00') #(#(#RGMethodDefinition #(#ZagToPythonVisitor #visitLiteral: #false)) #'2026-09-11T11:40:00.554-05:00') #(#(#RGMethodDefinition #(#ZagToPythonVisitor #outputFormattedIfElse: #false)) #'2026-09-11T19:13:14.526-05:00') #(#(#RGMethodDefinition #(#ZagIfElseConverter #acceptStatement:asVisitor: #false)) #'2026-09-15T11:02:43.599-05:00') #(#(#RGMethodDefinition #(#'ZagIfElseConverter class' #representsElse: #true)) #'2026-09-15T11:12:37.253-05:00') )
]

{ #category : 'code-critics' }
ManifestZagToPython class >> ruleLongMethodsRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#ZagToPythonVisitor #visitSend: #false)) #'2026-06-26T10:22:02.716-05:00') )
]

{ #category : 'code-critics' }
ManifestZagToPython class >> ruleReCyclomaticComplexityRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#ZagToPythonVisitor #visitSend: #false)) #'2026-06-26T10:45:51.904-05:00') )
]

{ #category : 'code-critics' }
ManifestZagToPython class >> ruleReGuardClauseRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#ZagArrayAccessIntervalTargetConverter #visit:asVisitor: #false)) #'2026-10-22T16:15:57.217-05:00') )
]

{ #category : 'code-critics' }
ManifestZagToPython class >> ruleReNilBranchRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#'ZagBinaryOperatorConverter class' #formatStringComponents: #true)) #'2026-12-04T09:48:51.355-05:00') )
]

{ #category : 'code-critics' }
ManifestZagToPython class >> ruleRefersToClassRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#'ZagOperatorConverter class' #pythonPrecedence: #true)) #'2026-09-16T08:58:36.633-05:00') )
]
