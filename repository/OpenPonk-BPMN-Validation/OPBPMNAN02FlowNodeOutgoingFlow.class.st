"
Validation rule verifying that standard flow nodes have at least one outgoing sequence flow, while compensation activities and event sub-processes have none.
"
Class {
	#name : 'OPBPMNAN02FlowNodeOutgoingFlow',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNAN02FlowNodeOutgoingFlow class >> targetClass [

	^ OPBPMNFlowNodeModel
]

{ #category : 'validating' }
OPBPMNAN02FlowNodeOutgoingFlow >> validateObject: anObject inModel: aModelContext [

	| hasOutgoingSequenceFlow |
	(anObject isKindOf: OPBPMNEndEventModel) ifTrue: [ ^ {  } ].
	((anObject isKindOf: OPBPMNIntermediateEventModel) and: [ anObject type = OPBPMNNodeType LinkThrow ]) ifTrue: [ ^ {  } ].
	hasOutgoingSequenceFlow := anObject outgoing anySatisfy: [ :eachFlow | eachFlow isKindOf: OPBPMNFlowModel ].
	((self isCompensationActivity: anObject) or: [ self isEventSubProcess: anObject ]) ifTrue: [
			hasOutgoingSequenceFlow ifFalse: [ ^ {  } ].
			^ { (self
				   errorFor: anObject
				   code: 'AN02'
				   detail: 'used as Compensation or Event Sub-Process cannot have outgoing Sequence Flow.') } ].
	((anObject owner isKindOf: OPBPMNSubProcessModel) and: [ anObject owner type = OPBPMNNodeType MarkerAdhoc ]) ifTrue: [ ^ {  } ].
	hasOutgoingSequenceFlow ifTrue: [ ^ {  } ].
	^ { (self errorFor: anObject code: 'AN02' detail: 'must have outgoing Sequence Flow.') }
]
