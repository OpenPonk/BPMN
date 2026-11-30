"
Validation rule warning when a diverging Exclusive, Inclusive, or Complex gateway has unlabeled non-default outgoing sequence flows.
"
Class {
	#name : 'OPBPMNGW07LabeledOutgoingFlows',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNGW07LabeledOutgoingFlows class >> targetClass [

	^ OPBPMNGatewayModel
]

{ #category : 'validating' }
OPBPMNGW07LabeledOutgoingFlows >> validateObject: anObject inModel: aModelContext [

	| outgoingSequenceFlows hasUnlabeledFlow |
	(anObject type = OPBPMNNodeType Parallel or: [ anObject type = OPBPMNNodeType Eventbased ]) ifTrue: [ ^ {  } ].
	outgoingSequenceFlows := anObject outgoing select: [ :each | each isKindOf: OPBPMNFlowModel ].
	outgoingSequenceFlows size > 1 ifFalse: [ ^ {  } ].
	hasUnlabeledFlow := outgoingSequenceFlows anySatisfy: [ :each |
		                    each type ~= 'Default' and: [ each name isNil or: [ each name trimBoth isEmpty ] ] ].
	hasUnlabeledFlow ifTrue: [
			^ { (self
				   warningFor: anObject
				   code: 'GW07'
				   detail: 'should have labeled outgoing flows (except Default Flow). Label should answer the Gateway condition.') } ].
	^ {  }
]
