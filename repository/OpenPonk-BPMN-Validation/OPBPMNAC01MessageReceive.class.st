"
Validation rule checking whether a Receive Task defines an incoming message flow according to the BPMN specification.
"
Class {
	#name : 'OPBPMNAC01MessageReceive',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNAC01MessageReceive class >> targetClass [

	^ OPBPMNActivityModel
]

{ #category : 'validating' }
OPBPMNAC01MessageReceive >> validateObject: anObject inModel: aModelContext [

	anObject type = OPBPMNNodeType Receive ifFalse: [ ^ {  } ].
	(anObject incoming anySatisfy: [ :each | each isKindOf: OPBPMNMessageFlowModel ]) ifTrue: [ ^ {  } ].
	^ { (self warningFor: anObject code: 'AC01' detail: 'of Message Receive type should have incoming Message Flow.') }
]
