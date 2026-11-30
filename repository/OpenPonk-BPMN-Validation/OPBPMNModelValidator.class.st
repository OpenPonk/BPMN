"
Model validator orchestrating all enabled BPMN 2.0 validation rules across a BPMN diagram model and its nested containers.
"
Class {
	#name : 'OPBPMNModelValidator',
	#superclass : 'OPModelValidator',
	#category : 'OpenPonk-BPMN-Validation-Validators',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Validators'
}

{ #category : 'private' }
OPBPMNModelValidator >> collectNodesFrom: aContainer into: aCollection [

	aContainer nodes do: [ :eachNode |
			aCollection add: eachNode.
			self collectNodesFrom: eachNode into: aCollection ]
]

{ #category : 'accessing' }
OPBPMNModelValidator >> documentationUrl [

	^ OPBPMNValidationRule documentationBaseUrl
]

{ #category : 'accessing' }
OPBPMNModelValidator >> modelContextFor: aModel [

	^ aModel rootOwner
]

{ #category : 'accessing' }
OPBPMNModelValidator >> ruleBaseClass [

	^ OPBPMNValidationRule
]

{ #category : 'accessing' }
OPBPMNModelValidator >> title [

	^ 'BPMN Validation Results'
]

{ #category : 'accessing' }
OPBPMNModelValidator >> validatedObjectsIn: aModel [

	| collected |
	collected := OrderedCollection new.
	self collectNodesFrom: aModel into: collected.
	^ collected
]
