"
I am the primary diagram controller for the BPMN editor. I manage the modeling palette, canvas interactions, element targeting rules, and the instantiation of BPMN elements.
"
Class {
	#name : 'OPBPMNDiagramController',
	#superclass : 'OPDiagramController',
	#category : 'OpenPonk-BPMN-Controllers',
	#package : 'OpenPonk-BPMN',
	#tag : 'Controllers'
}

{ #category : 'accessing' }
OPBPMNDiagramController class >> viewModelClass [
	^ OPBPMNModelViewModel
]

{ #category : 'connecting' }
OPBPMNDiagramController >> canBeTargetFor: aController [
	(super canBeTargetFor: aController) ifTrue: [ ^ true ].
	(aController isKindOf: OPBPMNBoundaryEventController) ifTrue: [ ^ false ].
	(aController isKindOf: OPBPMNLaneController) ifTrue: [ ^ false ].
	(aController isKindOf: OPBPMNPoolController) ifTrue: [
		^ self hasRootProcessElementsInDiagramOrModel not ].
	(aController isKindOf: OPBPMNDataObjectController) ifTrue: [
		^ self hasPoolsInDiagramOrModel not ].
	(aController modelClass inheritsFrom: OPBPMNFlowNodeModel) ifTrue: [
		^ self hasPoolsInDiagramOrModel not ].
	^ aController isKindOf: OPBPMNNodeController
]

{ #category : 'accessing' }
OPBPMNDiagramController >> controllerFactory [
	^ super controllerFactory
		register: OPBPMNActivityController forModel: OPBPMNActivityModel;
		register: OPBPMNStartEventController forModel: OPBPMNStartEventModel;
		register: OPBPMNEndEventController forModel: OPBPMNEndEventModel;
		register: OPBPMNIntermediateEventController forModel: OPBPMNIntermediateEventModel;
		register: OPBPMNGatewayController forModel: OPBPMNGatewayModel;
		register: OPBPMNPoolController forModel: OPBPMNPoolModel;
		register: OPBPMNLaneController forModel: OPBPMNLaneModel;
		register: OPBPMNSubProcessController forModel: OPBPMNSubProcessModel;
		register: OPBPMNCollapsedSubProcessController forModel: OPBPMNCollapsedSubProcessModel;
		register: OPBPMNBoundaryEventController forModel: OPBPMNBoundaryEventModel;
		register: OPBPMNDataObjectController forModel: OPBPMNDataObjectModel;
		register: OPBPMNAnnotationController forModel: OPBPMNAnnotationModel;
		register: OPBPMNFlowController forModel: OPBPMNFlowModel;
		register: OPBPMNDataFlowController forModel: OPBPMNDataFlowModel;
		register: OPBPMNMessageFlowController forModel: OPBPMNMessageFlowModel;
		register: OPBPMNAssociationController forModel: OPBPMNAssociationModel
]

{ #category : 'private' }
OPBPMNDiagramController >> hasPoolsInDiagramOrModel [
	(self controllers anySatisfy: [ :eachController |
		eachController isKindOf: OPBPMNPoolController ]) ifTrue: [ ^ true ].
	^ self model
		ifNotNil: [ :diagramModel |
			diagramModel nodes anySatisfy: [ :eachNode |
				eachNode isKindOf: OPBPMNPoolModel ] ]
		ifNil: [ false ]
]

{ #category : 'private' }
OPBPMNDiagramController >> hasRootProcessElementsInDiagramOrModel [
	(self controllers anySatisfy: [ :eachController |
		((eachController isKindOf: OPBPMNDataObjectController) or: [
			eachController modelClass inheritsFrom: OPBPMNFlowNodeModel ]) and: [
			eachController model isNil or: [
				eachController model enclosingPool == self model ] ] ]) ifTrue: [ ^ true ].
	^ self model
		ifNotNil: [ :diagramModel |
			diagramModel nodes anySatisfy: [ :eachNode |
				(eachNode isKindOf: OPBPMNFlowNodeModel) or: [
					eachNode isKindOf: OPBPMNDataObjectModel ] ] ]
		ifNil: [ false ]
]

{ #category : 'ui interaction' }
OPBPMNDiagramController >> initializePalette: aPalette [

	aPalette
		newCreationTool: 'Activity' factory: [ OPBPMNActivityController new ] icon: OPBPMNIcon current activity;
		newCreationTool: 'Start Event' factory: [ OPBPMNStartEventController new ] icon: OPBPMNIcon current startEvent;
		newCreationTool: 'Intermediate Event'
		factory: [ OPBPMNIntermediateEventController new ]
		icon: OPBPMNIcon current intermediateEvent;
		newCreationTool: 'End Event' factory: [ OPBPMNEndEventController new ] icon: OPBPMNIcon current endEvent;
		newCreationTool: 'Gateway' factory: [ OPBPMNGatewayController new ] icon: OPBPMNIcon current gateway;
		newCreationTool: 'Pool' factory: [ OPBPMNPoolController new ] icon: OPBPMNIcon current poolPalette;
		newCreationTool: 'Lane' factory: [ OPBPMNLaneController new ] icon: OPBPMNIcon current lanePalette;
		newCreationTool: 'Expanded SubProcess' factory: [ OPBPMNSubProcessController new ] icon: OPBPMNIcon current expandedSubprocess;
		newCreationTool: 'Collapsed SubProcess'
		factory: [ OPBPMNCollapsedSubProcessController new ]
		icon: OPBPMNIcon current subProcessCollapsed;
		newCreationTool: 'Boundary Event' factory: [ OPBPMNBoundaryEventController new ] icon: OPBPMNIcon current intermediateEvent;
		newCreationTool: 'Data Object' factory: [ OPBPMNDataObjectController new ] icon: OPBPMNIcon current dataObject16;
		newConnectionCreationTool: 'Sequence Flow' factory: [ OPBPMNFlowController new ] icon: OPBPMNIcon current sequenceFlow;
		newConnectionCreationTool: 'Message Flow' factory: [ OPBPMNMessageFlowController new ] icon: OPBPMNIcon current messageFlow;
		newConnectionCreationTool: 'Data Flow' factory: [ OPBPMNDataFlowController new ] icon: OPBPMNIcon current messageFlow;
		newConnectionCreationTool: 'Association' factory: [ OPBPMNAssociationController new ] icon: OPBPMNIcons accessLink16Icon;
		newCreationTool: 'Annotation' factory: [ OPBPMNAnnotationController new ] icon: (aPalette iconNamed: #smallLeftFlush)
]

{ #category : 'showing elements' }
OPBPMNDiagramController >> sortDiagramElementsTopologically: aCollection [

	| firstLane poolShape elementSet orderedLanes orderedLaneSet remainingElements |
	aCollection size <= 1 ifTrue: [ ^ super sortDiagramElementsTopologically: aCollection ].
	firstLane := aCollection
		             detect: [ :eachElement |
		             (eachElement isKindOf: OPBPMNLaneShape) and: [ eachElement owningElement isKindOf: OPBPMNPoolShape ] ]
		             ifNone: [ ^ super sortDiagramElementsTopologically: aCollection ].
	poolShape := firstLane owningElement.
	elementSet := aCollection asIdentitySet.
	orderedLanes := poolShape laneElements select: [ :eachLane | elementSet includes: eachLane ].
	orderedLaneSet := orderedLanes asIdentitySet.
	remainingElements := aCollection reject: [ :eachElement | orderedLaneSet includes: eachElement ].
	^ super sortDiagramElementsTopologically: orderedLanes , remainingElements
]
