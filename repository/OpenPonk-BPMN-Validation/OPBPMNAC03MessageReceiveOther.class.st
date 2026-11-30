"
Validation rule verifying that Send Tasks do not have incoming message flows.
"
Class {
	#name : 'OPBPMNAC03MessageReceiveOther',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNAC03MessageReceiveOther class >> targetClass [

	^ OPBPMNActivityModel
]

{ #category : 'validating' }
OPBPMNAC03MessageReceiveOther >> validateObject: anObject inModel: aModelContext [

	| hasIncomingMessageFlow |
	hasIncomingMessageFlow := anObject incoming anySatisfy: [ :eachFlow | eachFlow isKindOf: OPBPMNMessageFlowModel ].
	hasIncomingMessageFlow ifFalse: [ ^ {  } ].
	anObject type = OPBPMNNodeType Send ifFalse: [ ^ {  } ].
	^ { (self errorFor: anObject code: 'AC03' typedDetail: 'cannot have incoming Message Flow.') }
]
