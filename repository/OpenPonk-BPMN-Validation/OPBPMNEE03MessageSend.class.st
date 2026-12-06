"
Validation rule checking whether a Message End Event defines an outgoing message flow.
"
Class {
	#name : 'OPBPMNEE03MessageSend',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNEE03MessageSend class >> targetClass [

	^ OPBPMNEndEventModel
]

{ #category : 'validating' }
OPBPMNEE03MessageSend >> validateObject: anObject inModel: aModelContext [

	^ self validateOutgoingMessageFlowRequiredFor: anObject code: 'EE03'
]
