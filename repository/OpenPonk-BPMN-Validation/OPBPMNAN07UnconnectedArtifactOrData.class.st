"
Validation rule warning when a data object or text annotation is isolated from the process graph without a connecting data flow or association.
"
Class {
	#name : 'OPBPMNAN07UnconnectedArtifactOrData',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNAN07UnconnectedArtifactOrData class >> canValidate: anObject [

	^ (anObject isKindOf: OPBPMNDataObjectModel) or: [ anObject isKindOf: OPBPMNAnnotationModel ]
]

{ #category : 'accessing' }
OPBPMNAN07UnconnectedArtifactOrData class >> targetClass [

	^ OPBPMNNodeModel
]

{ #category : 'validating' }
OPBPMNAN07UnconnectedArtifactOrData >> validateObject: anObject inModel: aModelContext [

	| hasConnection |
	(anObject isKindOf: OPBPMNDataObjectModel) ifTrue: [
			hasConnection := anObject incoming , anObject outgoing anySatisfy: [ :eachEdge |
					                 (eachEdge isKindOf: OPBPMNDataFlowModel) or: [
							                 (eachEdge isKindOf: OPBPMNAssociationModel) and: [
								                 (eachEdge source isKindOf: OPBPMNFlowModel) or: [ eachEdge target isKindOf: OPBPMNFlowModel ] ] ] ].
			hasConnection ifFalse: [
					^ { (self
						   warningFor: anObject
						   code: 'AN07'
						   detail: 'should be connected to a process element via Data Flow or to a Sequence Flow via Association.') } ] ].
	(anObject isKindOf: OPBPMNAnnotationModel) ifTrue: [
			hasConnection := anObject incoming , anObject outgoing anySatisfy: [ :eachEdge | eachEdge isKindOf: OPBPMNAssociationModel ].
			hasConnection ifFalse: [
				^ { (self warningFor: anObject code: 'AN07' detail: 'should be connected to a diagram element via Association.') } ] ].
	^ {  }
]
