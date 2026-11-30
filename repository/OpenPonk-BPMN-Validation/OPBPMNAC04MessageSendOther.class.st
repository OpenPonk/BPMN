"
Validation rule verifying that Receive Tasks do not have outgoing message flows.
"
Class {
	#name : 'OPBPMNAC04MessageSendOther',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNAC04MessageSendOther class >> targetClass [

	^ OPBPMNActivityModel
]

{ #category : 'validating' }
OPBPMNAC04MessageSendOther >> validateObject: anObject inModel: aModelContext [

	| hasOutgoingMessageFlow |
	hasOutgoingMessageFlow := anObject outgoing anySatisfy: [ :eachFlow | eachFlow isKindOf: OPBPMNMessageFlowModel ].
	hasOutgoingMessageFlow ifFalse: [ ^ {  } ].
	anObject type = OPBPMNNodeType Receive ifFalse: [ ^ {  } ].
	^ { (self errorFor: anObject code: 'AC04' typedDetail: 'cannot have outgoing Message Flow.') }
]
