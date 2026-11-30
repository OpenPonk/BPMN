"
Validation rule ensuring that non-parallel, non-event-based gateways do not use conditional markers on outgoing sequence flows.
"
Class {
	#name : 'OPBPMNGW06NoConditionalOutgoingFlows',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNGW06NoConditionalOutgoingFlows class >> targetClass [

	^ OPBPMNGatewayModel
]

{ #category : 'validating' }
OPBPMNGW06NoConditionalOutgoingFlows >> validateObject: anObject inModel: aModelContext [

	| hasConditionalFlow |
	(anObject type = OPBPMNNodeType Parallel or: [ anObject type = OPBPMNNodeType Eventbased ]) ifTrue: [ ^ {  } ].
	hasConditionalFlow := anObject outgoing anySatisfy: [ :each |
		                      (each isKindOf: OPBPMNFlowModel) and: [ each type = 'Conditional' ] ].
	hasConditionalFlow ifTrue: [ ^ { (self errorFor: anObject code: 'GW06' detail: 'should not have conditional outgoing flows') } ].
	^ {  }
]
