"
Validation rule checking whether a Send Task defines an outgoing message flow.
"
Class {
	#name : 'OPBPMNAC02MessageSend',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNAC02MessageSend class >> targetClass [

	^ OPBPMNActivityModel
]

{ #category : 'validating' }
OPBPMNAC02MessageSend >> validateObject: anObject inModel: aModelContext [

	^ self validateOutgoingMessageFlowRequiredFor: anObject code: 'AC02'
]
