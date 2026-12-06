"
Validation rule verifying that Start Events receive message flows only when typed as Message, Multiple, or Parallel Multiple.
"
Class {
	#name : 'OPBPMNSE04MessageOther',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNSE04MessageOther class >> targetClass [

	^ OPBPMNStartEventModel
]

{ #category : 'validating' }
OPBPMNSE04MessageOther >> validateObject: anObject inModel: aModelContext [

	^ self validateIncomingMessageFlowAllowedFor: anObject code: 'SE04'
]
