"
Validation rule ensuring that flow nodes do not have solely conditional outgoing sequence flows without an unconditional or default alternative.
"
Class {
	#name : 'OPBPMNAN06OnlyConditionalFlow',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNAN06OnlyConditionalFlow class >> targetClass [

	^ OPBPMNFlowNodeModel
]

{ #category : 'validating' }
OPBPMNAN06OnlyConditionalFlow >> validateObject: anObject inModel: aModelContext [

	| outgoingSequenceFlows |
	outgoingSequenceFlows := anObject outgoing select: [ :eachFlow | eachFlow isKindOf: OPBPMNFlowModel ].
	(outgoingSequenceFlows isNotEmpty and: [ outgoingSequenceFlows allSatisfy: [ :eachFlow | eachFlow type = 'Conditional' ] ])
		ifTrue: [ ^ { (self errorFor: anObject code: 'AN06' detail: 'could not have outgoing only Conditional Flow.') } ].
	^ {  }
]
