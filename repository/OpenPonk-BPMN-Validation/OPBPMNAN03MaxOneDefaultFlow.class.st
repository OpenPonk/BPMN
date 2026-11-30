"
Validation rule ensuring that flow nodes define at most one valid default outgoing sequence flow alongside at least one alternative flow.
"
Class {
	#name : 'OPBPMNAN03MaxOneDefaultFlow',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNAN03MaxOneDefaultFlow class >> targetClass [

	^ OPBPMNFlowNodeModel
]

{ #category : 'validating' }
OPBPMNAN03MaxOneDefaultFlow >> validateObject: anObject inModel: aModelContext [

	| outgoingSequenceFlows defaultCount canHaveDefaultFlow |
	outgoingSequenceFlows := anObject outgoing select: [ :eachFlow | eachFlow isKindOf: OPBPMNFlowModel ].
	outgoingSequenceFlows ifEmpty: [ ^ {  } ].
	defaultCount := outgoingSequenceFlows count: [ :eachFlow | eachFlow type = 'Default' ].
	defaultCount isZero ifTrue: [ ^ {  } ].
	canHaveDefaultFlow := (anObject isKindOf: OPBPMNEventModel) not and: [
			                      ((anObject isKindOf: OPBPMNGatewayModel) and: [
				                       anObject type = OPBPMNNodeType Parallel or: [ anObject type = OPBPMNNodeType Eventbased ] ]) not ].
	(canHaveDefaultFlow and: [ defaultCount = 1 and: [ outgoingSequenceFlows size > 1 ] ]) ifTrue: [ ^ {  } ].
	^ { (self errorFor: anObject code: 'AN03' detail: 'could not have more than one Default Sequence Flow.') }
]
