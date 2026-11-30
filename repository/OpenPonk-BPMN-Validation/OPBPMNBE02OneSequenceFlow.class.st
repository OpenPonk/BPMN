"
Validation rule ensuring that standard boundary events have exactly one outgoing sequence flow and compensation boundary events connect via association to a compensation activity.
"
Class {
	#name : 'OPBPMNBE02OneSequenceFlow',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNBE02OneSequenceFlow class >> targetClass [

	^ OPBPMNBoundaryEventModel
]

{ #category : 'validating' }
OPBPMNBE02OneSequenceFlow >> validateObject: anObject inModel: aModelContext [

	| outgoingSequenceFlows isCompensation hasCompensationAssociation |
	outgoingSequenceFlows := anObject outgoing select: [ :eachFlow | eachFlow isKindOf: OPBPMNFlowModel ].
	isCompensation := anObject type = OPBPMNNodeType CatchCompensation or: [ anObject type = OPBPMNNodeType Compensation ].
	isCompensation ifTrue: [
			outgoingSequenceFlows ifNotEmpty: [
				^ { (self errorFor: anObject code: 'BE02' detail: 'of Compensation type cannot have outgoing Sequence Flow.') } ].
			hasCompensationAssociation := anObject outgoing anySatisfy: [ :eachEdge |
					                              (eachEdge isKindOf: OPBPMNAssociationModel) and: [
							                              (eachEdge target isKindOf: OPBPMNActivityModel) or: [
								                              (eachEdge target isKindOf: OPBPMNSubProcessModel) or: [
									                              eachEdge target isKindOf: OPBPMNCollapsedSubProcessModel ] ] ] ].
			hasCompensationAssociation ifTrue: [ ^ {  } ].
			^ { (self
				   errorFor: anObject
				   code: 'BE02'
				   detail: 'of Compensation type must have outgoing Association to a compensation Activity.') } ].
	outgoingSequenceFlows size ~= 1 ifTrue: [
		^ { (self errorFor: anObject code: 'BE02' detail: 'must have exactly one outgoing Sequence Flow (except Compensation type).') } ].
	^ {  }
]
