"
Validation rule ensuring that essential BPMN semantic elements carry descriptive text labels for process clarity.
"
Class {
	#name : 'OPBPMNAN05LabelValidation',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNAN05LabelValidation class >> targetClass [

	^ OPBPMNSemanticNodeModel
]

{ #category : 'validating' }
OPBPMNAN05LabelValidation >> validateObject: anObject inModel: aModelContext [

	| requiresLabel outgoingSequenceFlows |
	requiresLabel := true.
	((anObject isKindOf: OPBPMNStartEventModel) and: [ anObject type = OPBPMNNodeType None ]) ifTrue: [ requiresLabel := false ].
	(anObject isKindOf: OPBPMNGatewayModel) ifTrue: [
			outgoingSequenceFlows := self outgoingSequenceFlowsOf: anObject.
			(anObject type = OPBPMNNodeType Parallel or: [
				 anObject type = OPBPMNNodeType Eventbased or: [ outgoingSequenceFlows size <= 1 ] ]) ifTrue: [ requiresLabel := false ] ].
	(requiresLabel and: [ self isBlankName: anObject ]) ifTrue: [
		^ { (self warningFor: anObject code: 'AN05' detail: 'should be labeled.') } ].
	^ {  }
]
