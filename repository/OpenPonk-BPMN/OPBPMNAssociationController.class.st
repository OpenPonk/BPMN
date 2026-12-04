"
I manage the diagram interactions and connection rules for BPMN Associations, linking artifacts like text annotations to process elements.
"
Class {
	#name : 'OPBPMNAssociationController',
	#superclass : 'OPBPMNEdgeController',
	#category : 'OpenPonk-BPMN-Controllers',
	#package : 'OpenPonk-BPMN',
	#tag : 'Controllers'
}

{ #category : 'construction' }
OPBPMNAssociationController class >> diagramElementClass [

	^ OPBPMNAssociationShape
]

{ #category : 'accessing' }
OPBPMNAssociationController class >> viewModelClass [
	^ OPBPMNAssociationViewModel
]

{ #category : 'private' }
OPBPMNAssociationController >> canConnectCompensationSource: aSourceController toTarget: aTargetController [

	| sourceModel targetModel |
	((aSourceController isKindOf: OPBPMNBoundaryEventController) and: [
			 aSourceController model isNotNil and: [
					 (aSourceController model type = OPBPMNNodeType CatchCompensation or: [
						  aSourceController model type = OPBPMNNodeType Compensation ]) and: [
							 (aTargetController isKindOf: OPBPMNActivityController) or: [
								 (aTargetController isKindOf: OPBPMNSubProcessController) or: [
									 aTargetController isKindOf: OPBPMNCollapsedSubProcessController ] ] ] ] ]) ifFalse: [ ^ false ].
	sourceModel := aSourceController model.
	targetModel := aTargetController model.
	targetModel ifNil: [ ^ true ].
	sourceModel owner == targetModel ifTrue: [ ^ false ].
	(self enclosingSubProcessOf: sourceModel) == (self enclosingSubProcessOf: targetModel) ifFalse: [ ^ false ].
	^ sourceModel enclosingPool == targetModel enclosingPool
]

{ #category : 'private' }
OPBPMNAssociationController >> canConnectDataObjectAndSequenceFlowSource: aSourceController toTarget: aTargetController [

	| dataObjectController flowController dataObjectModel flowModel |
	((aSourceController isKindOf: OPBPMNDataObjectController) and: [ aTargetController isKindOf: OPBPMNFlowController ])
		ifTrue: [
				dataObjectController := aSourceController.
				flowController := aTargetController ]
		ifFalse: [
				((aSourceController isKindOf: OPBPMNFlowController) and: [ aTargetController isKindOf: OPBPMNDataObjectController ])
					ifTrue: [
							flowController := aSourceController.
							dataObjectController := aTargetController ]
					ifFalse: [ ^ false ] ].
	dataObjectModel := dataObjectController model.
	flowModel := flowController model.
	(dataObjectModel isNotNil and: [ dataObjectModel type ~= OPBPMNNodeType DataObject ]) ifTrue: [ ^ false ].
	(dataObjectModel isNil or: [ flowModel isNil ]) ifTrue: [ ^ true ].
	(self enclosingSubProcessOf: dataObjectModel) == (self enclosingSubProcessOf: flowModel) ifFalse: [ ^ false ].
	^ dataObjectModel enclosingPool == flowModel enclosingPool
]

{ #category : 'connecting' }
OPBPMNAssociationController >> canConnectSource: aSourceController toTarget: aTargetController [

	(super canConnectSource: aSourceController toTarget: aTargetController) ifFalse: [ ^ false ].
	aSourceController ifNil: [ ^ true ].
	aTargetController ifNil: [ ^ true ].
	(aSourceController isKindOf: OPBPMNAnnotationController) ifTrue: [ ^ self isValidAnnotationEndpoint: aTargetController ].
	(aTargetController isKindOf: OPBPMNAnnotationController) ifTrue: [ ^ self isValidAnnotationEndpoint: aSourceController ].
	(self canConnectDataObjectAndSequenceFlowSource: aSourceController toTarget: aTargetController) ifTrue: [ ^ true ].
	^ self canConnectCompensationSource: aSourceController toTarget: aTargetController
]

{ #category : 'private' }
OPBPMNAssociationController >> isValidAnnotationEndpoint: aController [

	(aController isKindOf: OPBPMNAnnotationController) ifTrue: [ ^ false ].
	(aController isKindOf: OPBPMNEdgeController) ifTrue: [
		^ (aController isKindOf: OPBPMNFlowController) or: [ aController isKindOf: OPBPMNMessageFlowController ] ].
	^ true
]
