"
Validation rule verifying that Start Events receive message flows only when typed as Message, Multiple, or Parallel Multiple.
"
Class {
	#name : 'OPBPMNSE04MessageOther',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNSE04MessageOther class >> targetClass [

	^ OPBPMNStartEventModel
]

{ #category : 'validating' }
OPBPMNSE04MessageOther >> validateObject: anObject inModel: aModelContext [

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
		   code: 'SE04'
		   detail: 'can have incoming Message Flow only as Message, Multiple, or ParallelMultiple type.') }
]
