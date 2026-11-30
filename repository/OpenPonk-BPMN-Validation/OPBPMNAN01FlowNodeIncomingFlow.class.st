"
Validation rule verifying that standard flow nodes have at least one incoming sequence flow, while compensation activities and event sub-processes have none.
"
Class {
	#name : 'OPBPMNAN01FlowNodeIncomingFlow',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNAN01FlowNodeIncomingFlow class >> targetClass [

	^ OPBPMNFlowNodeModel
]

{ #category : 'validating' }
OPBPMNAN01FlowNodeIncomingFlow >> validateObject: anObject inModel: aModelContext [

	| hasIncomingSequenceFlow |
	(anObject isKindOf: OPBPMNStartEventModel) ifTrue: [ ^ {  } ].
	((anObject isKindOf: OPBPMNIntermediateEventModel) and: [ anObject type = OPBPMNNodeType Link ]) ifTrue: [ ^ {  } ].
	hasIncomingSequenceFlow := anObject incoming anySatisfy: [ :eachFlow | eachFlow isKindOf: OPBPMNFlowModel ].
	((self isCompensationActivity: anObject) or: [ self isEventSubProcess: anObject ]) ifTrue: [
			hasIncomingSequenceFlow ifFalse: [ ^ {  } ].
			^ { (self
				   errorFor: anObject
				   code: 'AN01'
				   detail: 'used as Compensation or Event Sub-Process cannot have incoming Sequence Flow.') } ].
	((anObject owner isKindOf: OPBPMNSubProcessModel) and: [ anObject owner type = OPBPMNNodeType MarkerAdhoc ]) ifTrue: [ ^ {  } ].
	hasIncomingSequenceFlow ifTrue: [ ^ {  } ].
	^ { (self errorFor: anObject code: 'AN01' detail: 'must have incoming Sequence Flow.') }
]
