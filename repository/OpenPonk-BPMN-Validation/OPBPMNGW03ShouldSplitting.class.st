"
Validation rule warning when a gateway both merges multiple incoming flows and splits multiple outgoing flows simultaneously.
"
Class {
	#name : 'OPBPMNGW03ShouldSplitting',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNGW03ShouldSplitting class >> targetClass [

	^ OPBPMNGatewayModel
]

{ #category : 'validating' }
OPBPMNGW03ShouldSplitting >> validateObject: anObject inModel: aModelContext [

	| incomingSequenceFlows outgoingSequenceFlows |
	incomingSequenceFlows := anObject incoming select: [ :each | each isKindOf: OPBPMNFlowModel ].
	outgoingSequenceFlows := anObject outgoing select: [ :each | each isKindOf: OPBPMNFlowModel ].
	(incomingSequenceFlows size > 1 and: [ outgoingSequenceFlows size > 1 ]) ifTrue: [
		^ { (self warningFor: anObject code: 'GW03' detail: 'should be either merging or splitting.') } ].
	^ {  }
]
