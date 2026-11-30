"
Validation rule verifying that every gateway acts as a merging or splitting node with at least two incoming or two outgoing sequence flows.
"
Class {
	#name : 'OPBPMNGW02Splitting',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNGW02Splitting class >> targetClass [

	^ OPBPMNGatewayModel
]

{ #category : 'validating' }
OPBPMNGW02Splitting >> validateObject: anObject inModel: aModelContext [

	| incomingSequenceFlows outgoingSequenceFlows |
	incomingSequenceFlows := anObject incoming select: [ :each | each isKindOf: OPBPMNFlowModel ].
	outgoingSequenceFlows := anObject outgoing select: [ :each | each isKindOf: OPBPMNFlowModel ].
	(incomingSequenceFlows size < 2 and: [ outgoingSequenceFlows size < 2 ]) ifTrue: [
			^ { (self
				   errorFor: anObject
				   code: 'GW02'
				   detail: 'must be merging (more incoming sequence flows) or splitting  (more outgoing sequence flows).') } ].
	^ {  }
]
