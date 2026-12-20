"
Tests diagram controller interactions, lane containment, and pool management in BPMN diagrams.
"
Class {
	#name : 'OPBPMNDiagramControllerTest',
	#superclass : 'OPAbstractDiagramControllerTest',
	#category : 'OpenPonk-BPMN-Tests-Controllers',
	#package : 'OpenPonk-BPMN-Tests',
	#tag : 'Controllers'
}

{ #category : 'constants' }
OPBPMNDiagramControllerTest >> controllerClass [

	^ OPBPMNDiagramController
]

{ #category : 'constants' }
OPBPMNDiagramControllerTest >> diagramModelClass [

	^ OPBPMNModel
]

{ #category : 'constants' }
OPBPMNDiagramControllerTest >> modelClass [

	^ OPBPMNModel
]

{ #category : 'tests' }
OPBPMNDiagramControllerTest >> testControllerFactory [

	| factory expectedMappings |
	factory := controller controllerFactory.
	self assert: factory class identicalTo: OPControllerFactory.
	expectedMappings := {
		                    (OPBPMNActivityModel -> OPBPMNActivityController).
		                    (OPBPMNStartEventModel -> OPBPMNStartEventController).
		                    (OPBPMNEndEventModel -> OPBPMNEndEventController).
		                    (OPBPMNIntermediateEventModel -> OPBPMNIntermediateEventController).
		                    (OPBPMNGatewayModel -> OPBPMNGatewayController).
		                    (OPBPMNPoolModel -> OPBPMNPoolController).
		                    (OPBPMNLaneModel -> OPBPMNLaneController).
		                    (OPBPMNSubProcessModel -> OPBPMNSubProcessController).
		                    (OPBPMNCollapsedSubProcessModel -> OPBPMNCollapsedSubProcessController).
		                    (OPBPMNBoundaryEventModel -> OPBPMNBoundaryEventController).
		                    (OPBPMNDataObjectModel -> OPBPMNDataObjectController).
		                    (OPBPMNAnnotationModel -> OPBPMNAnnotationController).
		                    (OPBPMNFlowModel -> OPBPMNFlowController).
		                    (OPBPMNDataFlowModel -> OPBPMNDataFlowController).
		                    (OPBPMNMessageFlowModel -> OPBPMNMessageFlowController).
		                    (OPBPMNAssociationModel -> OPBPMNAssociationController) }.
	expectedMappings do: [ :eachMapping |
			| sampleModel |
			sampleModel := eachMapping key new.
			self assert: (factory hasControllerFor: sampleModel) description: (String streamContents: [ :stream |
						 stream << 'Controller factory must register '.
						 stream << eachMapping key name ]).
			self assert: (factory newControllerFor: sampleModel) class identicalTo: eachMapping value ].
	self
		deny: (factory hasControllerFor: OPBPMNModel new)
		description: 'Controller factory must not register diagram model OPBPMNModel'
]

{ #category : 'tests' }
OPBPMNDiagramControllerTest >> testHasPoolsAndRootElementsReturnFalseWithoutModel [

	| emptyDiagramController |
	emptyDiagramController := OPBPMNDiagramController new.
	self deny: emptyDiagramController hasPoolsInDiagramOrModel description: 'Diagram controller without a model must report no pools'.
	self
		deny: emptyDiagramController hasRootProcessElementsInDiagramOrModel
		description: 'Diagram controller without a model must report no root process elements'
]

{ #category : 'tests' }
OPBPMNDiagramControllerTest >> testInitializePalette [

	| palette entries expectedToolClasses |
	palette := OPPalette new.
	controller initializePalette: palette.
	self assert: palette items size equals: 18.
	entries := palette items select: [ :eachItem | eachItem class == OPPaletteEntry ].
	expectedToolClasses := {
		                       ('Activity' -> OPBPMNActivityController).
		                       ('Start Event' -> OPBPMNStartEventController).
		                       ('Intermediate Event' -> OPBPMNIntermediateEventController).
		                       ('End Event' -> OPBPMNEndEventController).
		                       ('Gateway' -> OPBPMNGatewayController).
		                       ('Pool' -> OPBPMNPoolController).
		                       ('Lane' -> OPBPMNLaneController).
		                       ('Expanded SubProcess' -> OPBPMNSubProcessController).
		                       ('Collapsed SubProcess' -> OPBPMNCollapsedSubProcessController).
		                       ('Boundary Event' -> OPBPMNBoundaryEventController).
		                       ('Data Object' -> OPBPMNDataObjectController).
		                       ('Sequence Flow' -> OPBPMNFlowController).
		                       ('Message Flow' -> OPBPMNMessageFlowController).
		                       ('Data Flow' -> OPBPMNDataFlowController).
		                       ('Association' -> OPBPMNAssociationController).
		                       ('Annotation' -> OPBPMNAnnotationController) }.
	self assert: (entries collect: #label as: Array) equals: { 'Select' } , (expectedToolClasses collect: #key).
	expectedToolClasses do: [ :eachPair |
			| entry createdController |
			entry := entries detect: [ :eachEntry | eachEntry label = eachPair key ].
			entry performAction.
			createdController := palette selectedTool instVarNamed: #controller.
			self assert: createdController class identicalTo: eachPair value ]
]

{ #category : 'tests' }
OPBPMNDiagramControllerTest >> testSortDiagramElementsTopologicallyOrdersPoolLanesInModelOrder [

	| processModel project diagram projectController orderDiagramController poolModel salesLane warehouseLane poolShape salesLaneShape warehouseLaneShape nonLaneChild startEventShape taskShape allNodeModels initialPositions beforePrependReopenPositions |
	processModel := OPBPMNExamples exampleOrderFulfillment.
	project := OPProject named: 'OrderFulfillmentSortLanes'.
	project addModel: processModel.
	diagram := OPOpenPonkDiagram forModelElement: processModel.
	project addDiagram: diagram.
	projectController := OPProjectController forProject: project.
	orderDiagramController := OPBPMNDiagramController new.
	projectController addDiagramController: orderDiagramController.
	orderDiagramController
		canvasPresenter: OPHeadlessCanvasPresenter new;
		diagramElement: diagram;
		model: processModel.
	orderDiagramController
		showAllElements;
		applyDefaultLayout.
	projectController undoManager clear.

	poolModel := (orderDiagramController controllers detect: [ :eachController |
		              (eachController isKindOf: OPBPMNPoolController) and: [ eachController model name = 'Order Fulfillment' ] ]) model.
	salesLane := poolModel laneNamed: 'Sales'.
	warehouseLane := poolModel laneNamed: 'Warehouse'.
	poolShape := (orderDiagramController controllerForModel: poolModel) diagramElement.
	salesLaneShape := (orderDiagramController controllerForModel: salesLane) diagramElement.
	warehouseLaneShape := (orderDiagramController controllerForModel: warehouseLane) diagramElement.
	startEventShape := (orderDiagramController controllers detect: [ :eachController |
		                    (eachController isKindOf: OPBPMNStartEventController) and: [ eachController model name = 'Order Placed' ] ])
		                   diagramElement.
	taskShape := (orderDiagramController controllers detect: [ :eachController |
		              (eachController isKindOf: OPBPMNActivityController) and: [ eachController model name = 'Check Stock' ] ])
		             diagramElement.
	nonLaneChild := OPBPMNAnnotationShape new.

	"1. Direct topological sort cases: empty/single, non-lane siblings, reversed pool lanes with extra non-lane element"
	self assertEmpty: (orderDiagramController sortDiagramElementsTopologically: #(  )).
	self assert: (orderDiagramController sortDiagramElementsTopologically: { poolShape }) equals: { poolShape }.
	self
		assert: (orderDiagramController sortDiagramElementsTopologically: {
					 startEventShape.
					 taskShape })
		equals: {
				startEventShape.
				taskShape }.
	self
		assert: (orderDiagramController sortDiagramElementsTopologically: {
					 nonLaneChild.
					 warehouseLaneShape.
					 salesLaneShape })
		equals: {
				salesLaneShape.
				warehouseLaneShape.
				nonLaneChild }.

	"2. Reopening diagram when poolShape ownedElements has lanes reversed must not displace Warehouse contents"
	allNodeModels := (orderDiagramController controllers select: [ :eachController |
		                  eachController diagramElement isKindOf: OPBoundNode ]) collect: #model as: Array.
	initialPositions := (allNodeModels collect: [ :eachModel |
		                     eachModel
		                     -> (orderDiagramController controllerForModel: eachModel) diagramElement roassalShape position copy ])
		                    asDictionary.

	orderDiagramController removeAllControllers.
	diagram removeRender.
	salesLaneShape owningElement: nil.
	warehouseLaneShape owningElement: nil.
	warehouseLaneShape owningElement: poolShape.
	salesLaneShape owningElement: poolShape.
	orderDiagramController showDiagramElement: diagram.

	allNodeModels do: [ :eachModel |
			self
				assert: (orderDiagramController controllerForModel: eachModel) diagramElement roassalShape position
				equals: (initialPositions at: eachModel) ].

	"3. Prepending a lane leaves new lane at end of poolShape ownedElements; reopening must preserve all displaced positions"
	(orderDiagramController controllerForModel: salesLane)
		addAsTargetFor: OPBPMNLaneController new
		onPosition: salesLaneShape roassalShape position - (0 @ 30).
	beforePrependReopenPositions := (allNodeModels collect: [ :eachModel |
		                                 eachModel
		                                 ->
		                                 (orderDiagramController controllerForModel: eachModel) diagramElement roassalShape position
			                                 copy ]) asDictionary.

	orderDiagramController removeAllControllers.
	diagram removeRender.
	orderDiagramController showDiagramElement: diagram.

	allNodeModels do: [ :eachModel |
			self
				assert: (orderDiagramController controllerForModel: eachModel) diagramElement roassalShape position
				equals: (beforePrependReopenPositions at: eachModel) ]
]
