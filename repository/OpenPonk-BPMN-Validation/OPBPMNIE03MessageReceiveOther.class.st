"
Validation rule verifying that catching Intermediate Events receive message flows only when typed as Message, Multiple, or Parallel Multiple.
"
Class {
	#name : 'OPBPMNIE03MessageReceiveOther',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNIE03MessageReceiveOther class >> canValidate: anObject [

	^ (super canValidate: anObject) or: [ anObject isKindOf: OPBPMNBoundaryEventModel ]
]

{ #category : 'accessing' }
OPBPMNIE03MessageReceiveOther class >> targetClass [

	^ OPBPMNIntermediateEventModel
]

{ #category : 'validating' }
OPBPMNIE03MessageReceiveOther >> validateObject: anObject inModel: aModelContext [

	^ self validateIncomingMessageFlowAllowedFor: anObject code: 'IE03'
]
