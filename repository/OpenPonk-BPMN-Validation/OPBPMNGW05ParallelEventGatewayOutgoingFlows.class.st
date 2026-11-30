"
Validation rule ensuring that Parallel and Event-Based Gateways do not have conditional or default outgoing sequence flows.
"
Class {
	#name : 'OPBPMNGW05ParallelEventGatewayOutgoingFlows',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNGW05ParallelEventGatewayOutgoingFlows class >> targetClass [

	^ OPBPMNGatewayModel
]

{ #category : 'validating' }
OPBPMNGW05ParallelEventGatewayOutgoingFlows >> validateObject: anObject inModel: aModelContext [

	| foundWrongFlow |
	(anObject type = OPBPMNNodeType Parallel or: [ anObject type = OPBPMNNodeType Eventbased ]) ifFalse: [ ^ {  } ].
	foundWrongFlow := anObject outgoing anySatisfy: [ :eachFlow |
		                  (eachFlow isKindOf: OPBPMNFlowModel) and: [ #( 'Conditional' 'Default' ) includes: eachFlow type ] ].
	foundWrongFlow ifFalse: [ ^ {  } ].
	^ { (self
		   errorFor: anObject
		   code: 'GW05'
		   detail: 'of type Parallel/Eventbased should not have conditional or default outgoing flows') }
]
