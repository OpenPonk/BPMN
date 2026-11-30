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

	(anObject type = OPBPMNNodeType Send and: [ anObject outgoing noneSatisfy: [ :each | each isKindOf: OPBPMNMessageFlowModel ] ])
		ifTrue: [ ^ { (self warningFor: anObject code: 'EE03' detail: 'of Message Send type should have outgoing Message Flow.') } ].
	^ {  }
]
