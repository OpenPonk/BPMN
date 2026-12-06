"
Validation rule checking whether a Message Start Event defines an incoming message flow.
"
Class {
	#name : 'OPBPMNSE03MessageReceive',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNSE03MessageReceive class >> targetClass [

	^ OPBPMNStartEventModel
]

{ #category : 'validating' }
OPBPMNSE03MessageReceive >> validateObject: anObject inModel: aModelContext [

	^ self validateIncomingMessageFlowRequiredFor: anObject code: 'SE03'
]
