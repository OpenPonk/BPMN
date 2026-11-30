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

	anObject type = OPBPMNNodeType Send ifFalse: [ ^ {  } ].
	(anObject outgoing anySatisfy: [ :each | each isKindOf: OPBPMNMessageFlowModel ]) ifTrue: [ ^ {  } ].
	^ { (self warningFor: anObject code: 'AC02' detail: 'of Message Send type should have outgoing Message Flow.') }
]
