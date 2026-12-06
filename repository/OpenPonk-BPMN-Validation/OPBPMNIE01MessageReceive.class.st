"
Validation rule checking whether a catching Message Intermediate Event defines an incoming message flow.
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

	^ self validateIncomingMessageFlowRequiredFor: anObject code: 'IE01'
]
