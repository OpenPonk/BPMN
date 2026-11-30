"
Validation rule verifying that throwing Intermediate Events emit message flows only when typed as Message Send or Multiple Throw.
"
Class {
	#name : 'OPBPMNIE04MessageSendOther',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNIE04MessageSendOther class >> targetClass [

	^ OPBPMNIntermediateEventModel
]

{ #category : 'validating' }
OPBPMNIE04MessageSendOther >> validateObject: anObject inModel: aModelContext [

	| hasOutgoingMessageFlow allowedTypes |
	hasOutgoingMessageFlow := anObject outgoing anySatisfy: [ :eachFlow | eachFlow isKindOf: OPBPMNMessageFlowModel ].
	hasOutgoingMessageFlow ifFalse: [ ^ {  } ].
	allowedTypes := {
		                OPBPMNNodeType Send.
		                OPBPMNNodeType MultipleThrow }.
	(allowedTypes includes: anObject type) ifTrue: [ ^ {  } ].
	^ { (self errorFor: anObject code: 'IE04' detail: 'can have outgoing Message Flow only as Message Send or MultipleThrow type.') }
]
