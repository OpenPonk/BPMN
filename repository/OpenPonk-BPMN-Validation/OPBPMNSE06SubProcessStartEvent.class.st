"
Validation rule checking start event triggers inside sub-processes. Ensures embedded sub-processes connected to sequence flows use untyped start events, while event sub-processes define an explicit start trigger.
"
Class {
	#name : 'OPBPMNSE06SubProcessStartEvent',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNSE06SubProcessStartEvent class >> targetClass [

	^ OPBPMNStartEventModel
]

{ #category : 'validating' }
OPBPMNSE06SubProcessStartEvent >> validateObject: anObject inModel: aModelContext [

	| parentSubProcess parentHasSequenceFlow |
	parentSubProcess := anObject owner.
	(parentSubProcess isKindOf: OPBPMNSubProcessModel) ifFalse: [ ^ {  } ].
	parentHasSequenceFlow := parentSubProcess incoming , parentSubProcess outgoing anySatisfy: [ :eachFlow |
		                         eachFlow isKindOf: OPBPMNFlowModel ].
	(parentHasSequenceFlow and: [ anObject type ~= OPBPMNNodeType None ]) ifTrue: [
		^ { (self errorFor: anObject code: 'SE06' detail: 'inside an embedded Sub-Process must be of None type.') } ].
	((self isEventSubProcess: parentSubProcess) and: [ anObject type = OPBPMNNodeType None ]) ifTrue: [
		^ { (self errorFor: anObject code: 'SE06' detail: 'inside an Event Sub-Process must have an event trigger type.') } ].
	^ {  }
]
