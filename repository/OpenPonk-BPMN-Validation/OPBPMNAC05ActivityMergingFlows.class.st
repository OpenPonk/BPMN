"
Validation rule warning when an activity or sub-process merges or splits multiple sequence flows instead of using an explicit gateway.
"
Class {
	#name : 'OPBPMNAC05ActivityMergingFlows',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNAC05ActivityMergingFlows class >> canValidate: anObject [

	^ (super canValidate: anObject) or: [
		  (anObject isKindOf: OPBPMNSubProcessModel) or: [ anObject isKindOf: OPBPMNCollapsedSubProcessModel ] ]
]

{ #category : 'accessing' }
OPBPMNAC05ActivityMergingFlows class >> targetClass [

	^ OPBPMNActivityModel
]

{ #category : 'validating' }
OPBPMNAC05ActivityMergingFlows >> validateObject: anObject inModel: aModelContext [

	| incomingSequenceFlows outgoingSequenceFlows |
	incomingSequenceFlows := anObject incoming select: [ :eachFlow | eachFlow isKindOf: OPBPMNFlowModel ].
	outgoingSequenceFlows := anObject outgoing select: [ :eachFlow | eachFlow isKindOf: OPBPMNFlowModel ].
	(incomingSequenceFlows size > 1 or: [ outgoingSequenceFlows size > 1 ]) ifTrue: [
		^ { (self warningFor: anObject code: 'AC05' detail: 'should not be used for merging or splitting flows.') } ].
	^ {  }
]
