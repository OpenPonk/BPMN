"
Validation rule verifying that catching Intermediate and Boundary Events receive message flows only when typed as Message, Multiple, or Parallel Multiple.
"
Class {
	#name : 'OPBPMNIE03MessageReceiveOther',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNIE03MessageReceiveOther class >> canValidate: anObject [

	^ (super canValidate: anObject) or: [ anObject isKindOf: OPBPMNBoundaryEventModel ]
]

{ #category : 'accessing' }
OPBPMNIE03MessageReceiveOther class >> targetClass [

	^ OPBPMNIntermediateEventModel
]

{ #category : 'validating' }
OPBPMNIE03MessageReceiveOther >> validateObject: anObject inModel: aModelContext [

	| hasIncomingMessageFlow allowedTypes |
	hasIncomingMessageFlow := anObject incoming anySatisfy: [ :eachFlow | eachFlow isKindOf: OPBPMNMessageFlowModel ].
	hasIncomingMessageFlow ifFalse: [ ^ {  } ].
	allowedTypes := {
		                OPBPMNNodeType Receive.
		                OPBPMNNodeType Multiple.
		                OPBPMNNodeType ParallelMultiple }.
	(allowedTypes includes: anObject type) ifTrue: [ ^ {  } ].
	^ { (self
		   errorFor: anObject
		   code: 'IE03'
		   detail: 'can have incoming Message Flow only as Message, Multiple, or ParallelMultiple type.') }
]
