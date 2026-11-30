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

	(anObject type = OPBPMNNodeType Receive and: [ anObject incoming noneSatisfy: [ :each | each isKindOf: OPBPMNMessageFlowModel ] ])
		ifTrue: [ ^ { (self warningFor: anObject code: 'SE03' detail: 'of Message Receive type should have incoming Message Flow.') } ].
	^ {  }
]
