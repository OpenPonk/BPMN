"
Validation rule checking whether a throwing Message Intermediate Event defines an outgoing message flow.
"
Class {
	#name : 'OPBPMNIE02MessageSend',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNIE02MessageSend class >> targetClass [

	^ OPBPMNIntermediateEventModel
]

{ #category : 'validating' }
OPBPMNIE02MessageSend >> validateObject: anObject inModel: aModelContext [

	anObject type = OPBPMNNodeType Send ifFalse: [ ^ {  } ].
	(anObject outgoing anySatisfy: [ :eachFlow | eachFlow isKindOf: OPBPMNMessageFlowModel ]) ifTrue: [ ^ {  } ].
	^ { (self warningFor: anObject code: 'IE02' detail: 'of Message Send type should have outgoing Message Flow.') }
]
