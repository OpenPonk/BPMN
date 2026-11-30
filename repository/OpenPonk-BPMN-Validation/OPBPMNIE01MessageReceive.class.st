"
Validation rule checking whether a catching Message Intermediate or Boundary Event defines an incoming message flow.
"
Class {
	#name : 'OPBPMNIE01MessageReceive',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNIE01MessageReceive class >> canValidate: anObject [

	^ (super canValidate: anObject) or: [ anObject isKindOf: OPBPMNBoundaryEventModel ]
]

{ #category : 'accessing' }
OPBPMNIE01MessageReceive class >> targetClass [

	^ OPBPMNIntermediateEventModel
]

{ #category : 'validating' }
OPBPMNIE01MessageReceive >> validateObject: anObject inModel: aModelContext [

	anObject type = OPBPMNNodeType Receive ifFalse: [ ^ {  } ].
	(anObject incoming anySatisfy: [ :eachFlow | eachFlow isKindOf: OPBPMNMessageFlowModel ]) ifTrue: [ ^ {  } ].
	^ { (self warningFor: anObject code: 'IE01' detail: 'of Message Receive type should have incoming Message Flow.') }
]
