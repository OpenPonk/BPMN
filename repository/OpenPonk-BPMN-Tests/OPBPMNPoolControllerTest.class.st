"
I am a unit test class verifying the behavior of OPBPMNPoolController, specifically testing parent assignments, structural containment, and figure refreshes.
"
Class {
	#name : 'OPBPMNPoolControllerTest',
	#superclass : 'OPBPMNSemanticNodeControllerTest',
	#category : 'OpenPonk-BPMN-Tests-Controllers',
	#package : 'OpenPonk-BPMN-Tests',
	#tag : 'Controllers'
}

{ #category : 'constants' }
OPBPMNPoolControllerTest class >> diagramElementClass [
	^ OPBPMNPoolShape
]

{ #category : 'constants' }
OPBPMNPoolControllerTest >> controllerClass [
	^ OPBPMNPoolController 
]

{ #category : 'constants' }
OPBPMNPoolControllerTest >> modelClass [
	^ OPBPMNPoolModel 
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testAddLaneAsTargetAlignsWithinPoolAndSupportsUndoRedo [
	"Verify that adding a lane from palette positions it within the pool and supports undo/redo without errors."

	| poolModel poolShape laneController laneShape undoManager expectedLaneWidth expectedLaneHeight expectedLaneCenterX expectedLaneCenterY |
	poolModel := OPBPMNPoolModel new name: 'Order Fulfillment'.
	diagramController model add: poolModel.
	controller model: poolModel.
	diagramController addController: controller.
	controller
		createDiagramElement;
		renderDiagramElement.
	diagramController showAllElements.

	poolShape := controller diagramElement.
	undoManager := diagramController undoManager.
	undoManager ifNil: [
			diagramController projectController ifNotNil: [ :projectController |
					projectController instVarNamed: #undoManager put: OPUndoManager new.
					undoManager := diagramController undoManager ] ].

	laneController := OPBPMNLaneController new.
	controller addAsTargetFor: laneController onPosition: 100 @ 100.

	laneShape := laneController diagramElement.
	self assert: laneShape roassalShape canvas identicalTo: diagramController canvas.
	expectedLaneWidth := poolShape roassalShape width - poolShape nameAreaWidth.
	expectedLaneHeight := poolShape roassalShape height.
	expectedLaneCenterX := poolShape roassalShape position x - (poolShape roassalShape width / 2) + poolShape nameAreaWidth
	                       + (expectedLaneWidth / 2).
	expectedLaneCenterY := poolShape roassalShape position y.

	self assert: laneShape roassalShape position x equals: expectedLaneCenterX.
	self assert: laneShape roassalShape position y equals: expectedLaneCenterY.
	self assert: laneShape roassalShape extent equals: expectedLaneWidth @ expectedLaneHeight.

	undoManager undo.
	self assertEmpty: poolModel lanes.
	self assertEmpty: poolShape laneShapes.

	undoManager redo.
	self assert: poolModel lanes size equals: 1.
	self assert: poolShape laneShapes size equals: 1.
	self assert: poolShape laneShapes first roassalShape position x equals: expectedLaneCenterX
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testAddingLaneDoesNotDisplaceFlowNodesInExistingLanes [
	| poolModel salesLaneModel warehouseLaneModel taskModel poolShape salesLaneShape taskShape initialTaskOffset newLaneController finalTaskOffset |
	poolModel := OPBPMNPoolModel new name: 'Order Fulfillment'.
	salesLaneModel := OPBPMNLaneModel new name: 'Sales'.
	warehouseLaneModel := OPBPMNLaneModel new name: 'Warehouse'.
	taskModel := OPBPMNActivityModel new name: 'Check Stock'.

	salesLaneModel add: taskModel.
	poolModel addLane: salesLaneModel.
	poolModel addLane: warehouseLaneModel.

	diagramController model add: poolModel.
	controller model: poolModel.
	diagramController addController: controller.
	controller
		createDiagramElement;
		renderDiagramElement.
	diagramController showAllElements.
	

	poolShape := controller diagramElement.
	salesLaneShape := (diagramController controllerForModel: salesLaneModel) diagramElement.
	taskShape := (diagramController controllerForModel: taskModel) diagramElement.

	initialTaskOffset := taskShape roassalShape position - ((salesLaneShape roassalShape position x - (salesLaneShape roassalShape width / 2)) @ (salesLaneShape roassalShape position y - (salesLaneShape roassalShape height / 2))).

	newLaneController := OPBPMNLaneController new.
	controller addAsTargetFor: newLaneController onPosition: (100 @ 800).

	finalTaskOffset := taskShape roassalShape position - ((salesLaneShape roassalShape position x - (salesLaneShape roassalShape width / 2)) @ (salesLaneShape roassalShape position y - (salesLaneShape roassalShape height / 2))).

	self assert: finalTaskOffset equals: initialTaskOffset
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testAddingLaneInMiddleDisplacesFlowNodesInSubsequentLanes [
	| poolModel firstLaneModel secondLaneModel newLaneModel taskModel secondLaneController taskController initialTaskPosition expectedTaskPosition |
	poolModel := OPBPMNPoolModel new name: 'Order Fulfillment'.
	firstLaneModel := OPBPMNLaneModel new name: 'Sales'.
	secondLaneModel := OPBPMNLaneModel new name: 'Warehouse'.
	taskModel := OPBPMNActivityModel new name: 'Check Stock'.
	secondLaneModel add: taskModel.
	poolModel addLane: firstLaneModel.
	poolModel addLane: secondLaneModel.

	diagramController model add: poolModel.
	controller model: poolModel.
	diagramController addController: controller.
	controller
		createDiagramElement;
		renderDiagramElement.
	diagramController showAllElements.
	

	secondLaneController := diagramController controllerForModel: secondLaneModel.
	taskController := diagramController controllerForModel: taskModel.
	initialTaskPosition := taskController diagramElement roassalShape position copy.

	"Insert new lane at index 2 (between Sales and Warehouse)"
	newLaneModel := OPBPMNLaneModel new name: 'Marketing'.
	poolModel addLane: newLaneModel before: secondLaneModel.
	diagramController showAllElements.
	

	expectedTaskPosition := initialTaskPosition + (0 @ 220).

	self 
		assert: taskController diagramElement roassalShape position 
		equals: expectedTaskPosition
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testAssignmentToParent [

	| otherPool |
	otherPool := self controllerClass new.
	otherPool diagramController: diagramController.
	self deny: (otherPool canBeTargetFor: controller) description: 'Pool controller must not accept another pool controller as child'.
	self
		deny: (controller canBeTargetFor: otherPool)
		description: 'Pool controller must not be targetable by another pool controller'
]

{ #category : 'tests - targeting' }
OPBPMNPoolControllerTest >> testCanBeTargetForLaneControllerEvenWhenPoolHasLanes [

	| poolModel laneController |
	poolModel := OPBPMNPoolModel new name: 'TestPool'.
	poolModel addLane: (OPBPMNLaneModel new name: 'ExistingLane').
	controller model: poolModel.
	laneController := OPBPMNLaneController new.
	self
		assert: (controller canBeTargetFor: laneController)
		description: 'Pool controller must accept lane controller even when pool already has lanes'
]

{ #category : 'tests - targeting' }
OPBPMNPoolControllerTest >> testCannotBeTargetForFlowNodeWhenPoolHasLanes [

	| poolModel laneModel activityController |
	poolModel := OPBPMNPoolModel new name: 'TestPool'.
	laneModel := OPBPMNLaneModel new name: 'TestLane'.
	poolModel addLane: laneModel.
	controller model: poolModel.
	activityController := OPBPMNActivityController new.
	self
		deny: (controller canBeTargetFor: activityController)
		description: 'Partitioned pool controller must reject direct flow node drops'
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testDisplacingLanesTranslatesInternalAndSharedEdgeWaypoints [

	| processModel project diagram projectController orderDiagramController poolModel salesLane salesLaneController salesLaneShape subProcessModel salesFlowShape subProcessFlowShape boundaryFlowShape crossLaneFlowShape warehouseFlowShape messageFlowShape flowAnnotationModel flowAssociationModel flowAssociationShape setSingleBendPoint initialWaypoints |
	processModel := OPBPMNExamples exampleOrderFulfillment.
	project := OPProject named: 'OrderFulfillmentWaypoints'.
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

	poolModel := (orderDiagramController controllers detect: [ :eachController |
		              (eachController isKindOf: OPBPMNPoolController) and: [ eachController model name = 'Order Fulfillment' ] ]) model.
	salesLane := poolModel laneNamed: 'Sales'.
	salesLaneController := orderDiagramController controllerForModel: salesLane.
	salesLaneShape := salesLaneController diagramElement.
	subProcessModel := (orderDiagramController controllers detect: [ :eachController |
		                    eachController isKindOf: OPBPMNSubProcessController ]) model.

	salesFlowShape := (orderDiagramController controllers detect: [ :eachController |
		                   (eachController isKindOf: OPBPMNFlowController) and: [ eachController model source name = 'Order Placed' ] ])
		                  diagramElement.
	subProcessFlowShape := (orderDiagramController controllers detect: [ :eachController |
			                        (eachController isKindOf: OPBPMNFlowController) and: [
				                        eachController model source owner == subProcessModel and: [
					                        eachController model target name = 'Order from Vendor' ] ] ]) diagramElement.
	boundaryFlowShape := (orderDiagramController controllers detect: [ :eachController |
		                      (eachController isKindOf: OPBPMNFlowController) and: [ eachController model name = 'SLA Breach' ] ])
		                     diagramElement.
	crossLaneFlowShape := (orderDiagramController controllers detect: [ :eachController |
		                       (eachController isKindOf: OPBPMNFlowController) and: [ eachController model name = 'In Stock' ] ])
		                      diagramElement.
	warehouseFlowShape := (orderDiagramController controllers detect: [ :eachController |
		                       (eachController isKindOf: OPBPMNFlowController) and: [
			                       eachController model source name = 'Prepare Shipment' ] ]) diagramElement.
	messageFlowShape := (orderDiagramController controllers detect: [ :eachController |
		                     eachController isKindOf: OPBPMNMessageFlowController ]) diagramElement.

	flowAnnotationModel := OPBPMNAnnotationModel new
		                       text: 'Bent flow note';
		                       yourself.
	flowAssociationModel := OPBPMNAssociationModel new
		                        source: flowAnnotationModel;
		                        target: salesFlowShape modelElement;
		                        associationDirection: OPBPMNAssociationModel associationDirectionNone;
		                        yourself.
	flowAnnotationModel addAssociation: flowAssociationModel.
	salesFlowShape modelElement addAssociation: flowAssociationModel.
	salesLane add: flowAnnotationModel.
	orderDiagramController
		showWithoutDependentInDiagramModel: flowAnnotationModel;
		showWithoutDependentInDiagramModel: flowAssociationModel.
	(orderDiagramController controllerForModel: flowAnnotationModel) diagramElement
		bounds: (OPNodeBounds withPosition: 180 @ 300 extent: 100 @ 40);
		updateRenderFromSelf.
	flowAssociationShape := (orderDiagramController controllerForModel: flowAssociationModel) diagramElement.
	projectController undoManager clear.

	setSingleBendPoint := [ :anEdgeShape :anOffset |
		                      | startPoint endPoint bendPoint |
		                      startPoint := anEdgeShape roassalShape controlPoints first.
		                      endPoint := anEdgeShape roassalShape controlPoints last.
		                      bendPoint := startPoint + endPoint / 2 + anOffset.
		                      anEdgeShape waypoints: {
				                      startPoint.
				                      bendPoint.
				                      endPoint }.
		                      anEdgeShape updateRenderFromSelf.
		                      bendPoint ].

	initialWaypoints := Dictionary newFrom: {
			                    (salesFlowShape -> (setSingleBendPoint value: salesFlowShape value: 0 @ -30)).
			                    (subProcessFlowShape -> (setSingleBendPoint value: subProcessFlowShape value: 0 @ -25)).
			                    (boundaryFlowShape -> (setSingleBendPoint value: boundaryFlowShape value: 0 @ 25)).
			                    (crossLaneFlowShape -> (setSingleBendPoint value: crossLaneFlowShape value: 20 @ 0)).
			                    (warehouseFlowShape -> (setSingleBendPoint value: warehouseFlowShape value: 0 @ -25)).
			                    (messageFlowShape -> (setSingleBendPoint value: messageFlowShape value: 30 @ 0)).
			                    (flowAssociationShape -> (setSingleBendPoint value: flowAssociationShape value: -15 @ 0)) }.

	"Phase A: Prepend lane before Sales -> Sales and Warehouse both shift by 0 @ 220; Customer does not"
	salesLaneController addAsTargetFor: OPBPMNLaneController new onPosition: salesLaneShape roassalShape position - (0 @ 30).

	{
		salesFlowShape.
		subProcessFlowShape.
		boundaryFlowShape.
		crossLaneFlowShape.
		warehouseFlowShape.
		flowAssociationShape } do: [ :eachEdgeShape |
			| expectedBendPoint |
			expectedBendPoint := (initialWaypoints at: eachEdgeShape) + (0 @ 220).
			self assert: eachEdgeShape roassalShape innerControlPoints equals: { expectedBendPoint }.
			self assert: eachEdgeShape innerWaypoints equals: { expectedBendPoint } ].
	self assert: messageFlowShape roassalShape innerControlPoints equals: { (initialWaypoints at: messageFlowShape) }.
	self assert: messageFlowShape innerWaypoints equals: { (initialWaypoints at: messageFlowShape) }.

	"Undo prepending lane -> all translated waypoints restore"
	projectController undoManager undo.
	{
		salesFlowShape.
		subProcessFlowShape.
		boundaryFlowShape.
		crossLaneFlowShape.
		warehouseFlowShape.
		flowAssociationShape.
		messageFlowShape } do: [ :eachEdgeShape |
			| expectedBendPoint |
			expectedBendPoint := initialWaypoints at: eachEdgeShape.
			self assert: eachEdgeShape roassalShape innerControlPoints equals: { expectedBendPoint }.
			self assert: eachEdgeShape innerWaypoints equals: { expectedBendPoint } ].

	"Phase B: Insert middle lane -> only Warehouse shifts by 0 @ 220; cross-lane flow keeps its waypoint"
	salesLaneController addAsTargetFor: OPBPMNLaneController new onPosition: salesLaneShape roassalShape position + (0 @ 30).

	self
		assert: warehouseFlowShape roassalShape innerControlPoints
		equals: { ((initialWaypoints at: warehouseFlowShape) + (0 @ 220)) }.
	self assert: warehouseFlowShape innerWaypoints equals: { ((initialWaypoints at: warehouseFlowShape) + (0 @ 220)) }.
	self assert: crossLaneFlowShape roassalShape innerControlPoints equals: { (initialWaypoints at: crossLaneFlowShape) }.
	self assert: crossLaneFlowShape innerWaypoints equals: { (initialWaypoints at: crossLaneFlowShape) }
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testFigureRefresh [

	| text |
	controller createModelIn: diagramController model.
	diagramController addController: controller.
	controller
		createDiagramElement;
		renderDiagramElement.
	self assert: controller diagramElement nameLabel text equals: ''.
	controller model name: 'new name'.

	text := controller diagramElement nameLabel text.
	self assert: text equals: 'new name'
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testFlowNodesDisplacedWhenLaneRelocatedInLayout [

	| poolModel firstLaneModel secondLaneModel taskModel secondLaneController taskController initialTaskPosition lanePositionDelta expectedTaskPosition initialLanePosition |
	poolModel := OPBPMNPoolModel new name: 'Order Fulfillment'.
	firstLaneModel := OPBPMNLaneModel new name: 'Sales'.
	secondLaneModel := OPBPMNLaneModel new name: 'Warehouse'.
	taskModel := OPBPMNActivityModel new name: 'Ship Goods'.
	secondLaneModel add: taskModel.
	poolModel addLane: firstLaneModel.
	poolModel addLane: secondLaneModel.
	diagramController model add: poolModel.
	controller model: poolModel.
	diagramController addController: controller.
	controller
		createDiagramElement;
		renderDiagramElement.
	diagramController showAllElements.
	

	secondLaneController := diagramController controllerForModel: secondLaneModel.
	taskController := diagramController controllerForModel: taskModel.
	initialLanePosition := secondLaneController diagramElement roassalShape position.
	initialTaskPosition := taskController diagramElement roassalShape position.

	poolModel removeLane: firstLaneModel.

	lanePositionDelta := secondLaneController diagramElement roassalShape position - initialLanePosition.
	expectedTaskPosition := initialTaskPosition + lanePositionDelta.
	self assert: lanePositionDelta y equals: -220.
	self assert: taskController diagramElement roassalShape position equals: expectedTaskPosition
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testIsBlackBoxReturnsTrueWhenModelIsNil [

	self assert: OPBPMNPoolController new isBlackBox description: 'Pool controller without a model must default to black-box'
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testMovingPoolDragsAllContainedLanes [

	| poolModel laneModel poolShape laneController laneShape initialLanePosition dragDelta |
	poolModel := OPBPMNPoolModel new name: 'Order Fulfillment'.
	laneModel := OPBPMNLaneModel new name: 'Sales'.
	poolModel addLane: laneModel.
	diagramController model add: poolModel.
	controller model: poolModel.
	diagramController addController: controller.
	controller
		createDiagramElement;
		renderDiagramElement.
	diagramController showAllElements.


	laneController := diagramController controllerForModel: laneModel.
	poolShape := controller diagramElement.
	laneShape := laneController diagramElement roassalShape.
	initialLanePosition := laneShape position copy.
	self denyCollection: poolShape innerDraggableRoassalShapes includesAny: { laneShape }.

	dragDelta := 50 @ 30.
	poolShape roassalShape translateBy: dragDelta.

	self assert: laneShape position equals: initialLanePosition + dragDelta
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testPoolExpandsDownwardsWhenAddingSubsequentLanes [
	| poolModel firstLaneModel secondLaneModel poolShape initialHeight newHeight initialCenter newCenter |
	poolModel := OPBPMNPoolModel new name: 'Order Fulfillment'.
	firstLaneModel := OPBPMNLaneModel new name: 'Sales'.
	poolModel addLane: firstLaneModel.
	diagramController model add: poolModel.
	controller model: poolModel.
	diagramController addController: controller.
	controller
		createDiagramElement;
		renderDiagramElement.
	diagramController showAllElements.

	poolShape := controller diagramElement.
	initialHeight := poolShape roassalShape height.
	initialCenter := poolShape roassalShape position.

	secondLaneModel := OPBPMNLaneModel new name: 'Warehouse'.
	poolModel addLane: secondLaneModel.
	diagramController showAllElements.

	newHeight := poolShape roassalShape height.
	newCenter := poolShape roassalShape position.
	self assert: newHeight equals: initialHeight + 220.
	self assert: newCenter y equals: initialCenter y + (220 / 2)
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testPoolShrinksUpwardsWhenRemovingLaneWithRemainingLanes [
	| poolModel firstLaneModel secondLaneModel poolShape initialHeight newHeight initialCenter newCenter |
	poolModel := OPBPMNPoolModel new name: 'Order Fulfillment'.
	firstLaneModel := OPBPMNLaneModel new name: 'Sales'.
	secondLaneModel := OPBPMNLaneModel new name: 'Warehouse'.
	poolModel addLane: firstLaneModel.
	poolModel addLane: secondLaneModel.
	diagramController model add: poolModel.
	controller model: poolModel.
	diagramController addController: controller.
	controller
		createDiagramElement;
		renderDiagramElement.
	diagramController showAllElements.
	
	
	poolShape := controller diagramElement.
	initialHeight := poolShape roassalShape height.
	initialCenter := poolShape roassalShape position.
	
	poolModel removeLane: secondLaneModel.
	
	
	newHeight := poolShape roassalShape height.
	newCenter := poolShape roassalShape position.
	self assert: newHeight equals: initialHeight - 220.
	self assert: newCenter y equals: initialCenter y - (220 / 2)
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testPrependingLaneDisplacesSubProcessContentsUpdatesBoundsAndSupportsUndoRedo [

	| processModel project diagram projectController orderDiagramController poolModel salesLaneController salesLaneShape subProcessModel subStartModel vendorTaskModel subEndModel boundaryModel customerPoolModel movedNodeModels initialShapePositions initialBoundsPositions initialBoundaryPosition initialCustomerPosition newLaneController |
	processModel := OPBPMNExamples exampleOrderFulfillment.
	project := OPProject named: 'OrderFulfillmentIssue1'.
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
	customerPoolModel := (orderDiagramController controllers detect: [ :eachController |
		                      (eachController isKindOf: OPBPMNPoolController) and: [ eachController model name = 'Customer' ] ]) model.
	salesLaneController := orderDiagramController controllerForModel: (poolModel laneNamed: 'Sales').
	salesLaneShape := salesLaneController diagramElement.
	subProcessModel := (orderDiagramController controllers detect: [ :eachController |
		                    eachController isKindOf: OPBPMNSubProcessController ]) model.
	subStartModel := (orderDiagramController controllers detect: [ :eachController |
		                  (eachController isKindOf: OPBPMNStartEventController) and: [ eachController model owner == subProcessModel ] ])
		                 model.
	vendorTaskModel := (orderDiagramController controllers detect: [ :eachController |
		                    (eachController isKindOf: OPBPMNActivityController) and: [ eachController model name = 'Order from Vendor' ] ])
		                   model.
	subEndModel := (orderDiagramController controllers detect: [ :eachController |
		                (eachController isKindOf: OPBPMNEndEventController) and: [ eachController model name = 'Vendor Ordered' ] ])
		               model.
	boundaryModel := (orderDiagramController controllers detect: [ :eachController |
		                  eachController isKindOf: OPBPMNBoundaryEventController ]) model.

	movedNodeModels := (orderDiagramController controllers select: [ :eachController |
			                    (eachController diagramElement isKindOf: OPBoundNode) and: [
					                    eachController diagramElement isPositionableByUser and: [
						                    eachController model ~~ poolModel and: [ eachController model ~~ customerPoolModel ] ] ] ])
		                   collect: #model
		                   as: Array.
	self assertCollection: movedNodeModels includesAll: {
			subProcessModel.
			subStartModel.
			vendorTaskModel.
			subEndModel }.

	initialShapePositions := (movedNodeModels collect: [ :eachModel |
		                          eachModel
		                          -> (orderDiagramController controllerForModel: eachModel) diagramElement roassalShape position copy ])
		                         asDictionary.
	initialBoundsPositions := (movedNodeModels collect: [ :eachModel |
		                           eachModel
		                           -> (orderDiagramController controllerForModel: eachModel) diagramElement bounds position copy ])
		                          asDictionary.
	initialBoundaryPosition := (orderDiagramController controllerForModel: boundaryModel) diagramElement roassalShape position copy.
	initialCustomerPosition := (orderDiagramController controllerForModel: customerPoolModel) diagramElement roassalShape position
		                           copy.

	newLaneController := OPBPMNLaneController new.
	salesLaneController addAsTargetFor: newLaneController onPosition: salesLaneShape roassalShape position - (0 @ 30).

	self assert: (poolModel lanes collect: #name as: Array) equals: #( '' 'Sales' 'Warehouse' ).
	movedNodeModels do: [ :eachModel |
			| eachShape |
			eachShape := (orderDiagramController controllerForModel: eachModel) diagramElement.
			self assert: eachShape roassalShape position equals: (initialShapePositions at: eachModel) + (0 @ 220).
			self assert: eachShape bounds position equals: (initialBoundsPositions at: eachModel) + (0 @ 220) ].
	self
		assert: (orderDiagramController controllerForModel: boundaryModel) diagramElement roassalShape position
		equals: initialBoundaryPosition + (0 @ 220).
	self
		assert: (orderDiagramController controllerForModel: customerPoolModel) diagramElement roassalShape position
		equals: initialCustomerPosition.

	projectController undoManager undo.
	self assert: (poolModel lanes collect: #name as: Array) equals: #( 'Sales' 'Warehouse' ).
	movedNodeModels do: [ :eachModel |
			| eachShape |
			eachShape := (orderDiagramController controllerForModel: eachModel) diagramElement.
			self assert: eachShape roassalShape position equals: (initialShapePositions at: eachModel).
			self assert: eachShape bounds position equals: (initialBoundsPositions at: eachModel) ].
	self
		assert: (orderDiagramController controllerForModel: boundaryModel) diagramElement roassalShape position
		equals: initialBoundaryPosition.

	projectController undoManager redo.
	self assert: (poolModel lanes collect: #name as: Array) equals: #( '' 'Sales' 'Warehouse' ).
	movedNodeModels do: [ :eachModel |
			| eachShape |
			eachShape := (orderDiagramController controllerForModel: eachModel) diagramElement.
			self assert: eachShape roassalShape position equals: (initialShapePositions at: eachModel) + (0 @ 220).
			self assert: eachShape bounds position equals: (initialBoundsPositions at: eachModel) + (0 @ 220) ]
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testRemovingLaneInMiddleDisplacesFlowNodesUpwardInSubsequentLanes [
	| poolModel firstLaneModel secondLaneModel thirdLaneModel taskModel thirdLaneController taskController initialTaskPosition expectedTaskPosition |
	poolModel := OPBPMNPoolModel new name: 'Order Fulfillment'.
	firstLaneModel := OPBPMNLaneModel new name: 'Sales'.
	secondLaneModel := OPBPMNLaneModel new name: 'Quality'.
	thirdLaneModel := OPBPMNLaneModel new name: 'Warehouse'.
	taskModel := OPBPMNActivityModel new name: 'Ship Goods'.
	thirdLaneModel add: taskModel.
	poolModel addLane: firstLaneModel.
	poolModel addLane: secondLaneModel.
	poolModel addLane: thirdLaneModel.

	diagramController model add: poolModel.
	controller model: poolModel.
	diagramController addController: controller.
	controller
		createDiagramElement;
		renderDiagramElement.
	diagramController showAllElements.
	

	thirdLaneController := diagramController controllerForModel: thirdLaneModel.
	taskController := diagramController controllerForModel: taskModel.
	initialTaskPosition := taskController diagramElement roassalShape position copy.

	"Remove middle lane (Quality)"
	poolModel removeLane: secondLaneModel.
	

	expectedTaskPosition := initialTaskPosition - (0 @ 220).

	self 
		assert: taskController diagramElement roassalShape position 
		equals: expectedTaskPosition
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testRemovingWarehouseAfterInsertingMiddleLaneRestoresElementsInsideWarehouseOnUndo [

	| processModel project diagram projectController orderDiagramController poolModel salesLane warehouseLane salesLaneController warehouseElementModels initialPositions afterInsertWarehouseRect afterInsertPositions middleLaneRect restoredWarehouseRect |
	processModel := OPBPMNExamples exampleOrderFulfillment.
	project := OPProject named: 'OrderFulfillmentIssue3'.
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
	salesLaneController := orderDiagramController controllerForModel: salesLane.
	warehouseElementModels := warehouseLane elements copy asArray.
	self assert: warehouseElementModels size equals: 4.
	initialPositions := (warehouseElementModels collect: [ :eachModel |
		                     eachModel
		                     -> (orderDiagramController controllerForModel: eachModel) diagramElement roassalShape position copy ])
		                    asDictionary.

	"1. Insert new lane in the middle (below center of Sales)"
	salesLaneController
		addAsTargetFor: OPBPMNLaneController new
		onPosition: salesLaneController diagramElement roassalShape position + (0 @ 30).

	self assert: (poolModel lanes collect: #name as: Array) equals: #( 'Sales' '' 'Warehouse' ).
	afterInsertWarehouseRect := (orderDiagramController controllerForModel: warehouseLane) diagramElement roassalShape
		                            encompassingRectangle copy.
	afterInsertPositions := (warehouseElementModels collect: [ :eachModel |
		                         eachModel
		                         -> (orderDiagramController controllerForModel: eachModel) diagramElement roassalShape position copy ])
		                        asDictionary.
	warehouseElementModels do: [ :eachModel |
			| eachShape |
			eachShape := (orderDiagramController controllerForModel: eachModel) diagramElement.
			self assert: eachShape roassalShape position equals: (initialPositions at: eachModel) + (0 @ 220).
			self assert: eachShape bounds position equals: (initialPositions at: eachModel) + (0 @ 220) ].

	"2. Remove Warehouse lane and Undo"
	orderDiagramController removeModelElement: warehouseLane.
	self assert: (poolModel lanes collect: #name as: Array) equals: #( 'Sales' '' ).

	projectController undoManager undo.
	self assert: (poolModel lanes collect: #name as: Array) equals: #( 'Sales' '' 'Warehouse' ).
	middleLaneRect := (orderDiagramController controllerForModel: poolModel lanes second) diagramElement roassalShape
		                  encompassingRectangle.
	restoredWarehouseRect := (orderDiagramController controllerForModel: warehouseLane) diagramElement roassalShape
		                         encompassingRectangle.
	self assert: restoredWarehouseRect equals: afterInsertWarehouseRect.
	warehouseElementModels do: [ :eachModel |
			| eachShape |
			eachShape := (orderDiagramController controllerForModel: eachModel) diagramElement.
			self assert: eachShape roassalShape position equals: (afterInsertPositions at: eachModel).
			self assert: eachShape bounds position equals: (afterInsertPositions at: eachModel).
			self
				assert: (restoredWarehouseRect containsPoint: eachShape roassalShape position)
				description: 'Restored Warehouse element must lie inside restored Warehouse lane'.
			self
				deny: (middleLaneRect containsPoint: eachShape roassalShape position)
				description: 'Restored Warehouse element must not lie inside the middle lane' ].

	"3. Redo, Undo again, and Undo middle-lane insertion"
	projectController undoManager redo.
	self assert: (poolModel lanes collect: #name as: Array) equals: #( 'Sales' '' ).

	projectController undoManager undo.
	warehouseElementModels do: [ :eachModel |
			| eachShape |
			eachShape := (orderDiagramController controllerForModel: eachModel) diagramElement.
			self assert: eachShape roassalShape position equals: (afterInsertPositions at: eachModel) ].

	projectController undoManager undo.
	self assert: (poolModel lanes collect: #name as: Array) equals: #( 'Sales' 'Warehouse' ).
	warehouseElementModels do: [ :eachModel |
			| eachShape |
			eachShape := (orderDiagramController controllerForModel: eachModel) diagramElement.
			self assert: eachShape roassalShape position equals: (initialPositions at: eachModel).
			self assert: eachShape bounds position equals: (initialPositions at: eachModel) ]
]

{ #category : 'tests - resizing' }
OPBPMNPoolControllerTest >> testResizingPoolFromLeftEdgeDoesNotDisplaceFlowNodesInLane [

	| poolModel laneModel taskModel poolShape taskShape initialTaskPosition resizableInteraction leftHandle dragEvent |
	poolModel := OPBPMNPoolModel new name: 'Order Fulfillment'.
	laneModel := OPBPMNLaneModel new name: 'Sales'.
	taskModel := OPBPMNActivityModel new name: 'Check Stock'.
	laneModel add: taskModel.
	poolModel addLane: laneModel.

	diagramController model add: poolModel.
	controller model: poolModel.
	diagramController addController: controller.
	controller
		createDiagramElement;
		renderDiagramElement.
	diagramController showAllElements.

	poolShape := controller diagramElement.
	taskShape := (diagramController controllerForModel: taskModel) diagramElement.
	initialTaskPosition := taskShape roassalShape position copy.

	resizableInteraction := poolShape roassalShape propertyAt: OPRSResizable ifAbsent: [ nil ].
	self assert: resizableInteraction class identicalTo: OPRSResizable.
	resizableInteraction showHandles: (RSSelectionChangedEvent new
			 shape: poolShape roassalShape;
			 canvas: poolShape roassalShape canvas;
			 yourself).
	leftHandle := resizableInteraction handles
		              detect: [ :eachHandle |
				              eachHandle model
					              ifNotNil: [ :handleModel | handleModel class == Association and: [ handleModel key = #leftCenter ] ]
					              ifNil: [ false ] ]
		              ifNone: [ nil ].
	self assert: leftHandle class identicalTo: RSEllipse.
	self assert: leftHandle model key equals: #leftCenter.

	resizableInteraction handleDragStarted: nil.
	leftHandle position: leftHandle position x - 80 @ leftHandle position y.
	dragEvent := RSMouseDragging new
		             shape: leftHandle;
		             position: leftHandle position;
		             step: -80 @ 0;
		             yourself.
	resizableInteraction updateCurrentShape: dragEvent.
	resizableInteraction handleDragEnded: nil.

	self assert: taskShape roassalShape position equals: initialTaskPosition
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testResizingPoolPreservesFlowNodesPositions [

	| poolModel firstLaneModel secondLaneModel firstTaskModel secondTaskModel poolShape firstTaskShape secondTaskShape firstTaskInitialPosition secondTaskInitialPosition resizableInteraction bottomCenterHandle dragEvent |
	poolModel := OPBPMNPoolModel new name: 'Order Fulfillment'.
	firstLaneModel := OPBPMNLaneModel new name: 'Sales'.
	secondLaneModel := OPBPMNLaneModel new name: 'Warehouse'.
	firstTaskModel := OPBPMNActivityModel new name: 'Check Stock'.
	secondTaskModel := OPBPMNActivityModel new name: 'Ship Items'.

	firstLaneModel add: firstTaskModel.
	secondLaneModel add: secondTaskModel.
	poolModel addLane: firstLaneModel.
	poolModel addLane: secondLaneModel.

	diagramController model add: poolModel.
	controller model: poolModel.
	diagramController addController: controller.
	controller
		createDiagramElement;
		renderDiagramElement.
	diagramController showAllElements.

	poolShape := controller diagramElement.
	firstTaskShape := (diagramController controllerForModel: firstTaskModel) diagramElement.
	secondTaskShape := (diagramController controllerForModel: secondTaskModel) diagramElement.

	firstTaskInitialPosition := firstTaskShape roassalShape position copy.
	secondTaskInitialPosition := secondTaskShape roassalShape position copy.

	resizableInteraction := poolShape roassalShape propertyAt: OPRSResizable ifAbsent: [ nil ].
	self assert: resizableInteraction class identicalTo: OPRSResizable.

	resizableInteraction showHandles: (RSSelectionChangedEvent new
			 shape: poolShape roassalShape;
			 canvas: poolShape roassalShape canvas;
			 yourself).
	bottomCenterHandle := resizableInteraction handles
		                      detect: [ :eachHandle |
				                      eachHandle model
					                      ifNotNil: [ :handleModel | handleModel class == Association and: [ handleModel key = #bottomCenter ] ]
					                      ifNil: [ false ] ]
		                      ifNone: [ nil ].
	self assert: bottomCenterHandle class identicalTo: RSEllipse.
	self assert: bottomCenterHandle model key equals: #bottomCenter.

	resizableInteraction handleDragStarted: nil.
	bottomCenterHandle position: bottomCenterHandle position x @ (bottomCenterHandle position y + 100).
	dragEvent := RSMouseDragging new
		             shape: bottomCenterHandle;
		             position: bottomCenterHandle position;
		             step: 0 @ 100;
		             yourself.
	resizableInteraction updateCurrentShape: dragEvent.
	resizableInteraction handleDragEnded: nil.

	self assert: firstTaskShape roassalShape position - firstTaskInitialPosition equals: 0 @ 0.
	self assert: secondTaskShape roassalShape position - secondTaskInitialPosition equals: 0 @ 0
]

{ #category : 'tests - resizing' }
OPBPMNPoolControllerTest >> testResizingPoolRelocatesLanes [

	| poolModel firstLaneModel secondLaneModel poolShape firstLaneController firstLaneShape initialFirstLaneHeight |
	poolModel := OPBPMNPoolModel new name: 'Order Fulfillment'.
	firstLaneModel := OPBPMNLaneModel new name: 'Sales'.
	secondLaneModel := OPBPMNLaneModel new name: 'Warehouse'.
	poolModel addLane: firstLaneModel.
	poolModel addLane: secondLaneModel.
	diagramController model add: poolModel.
	controller model: poolModel.
	diagramController addController: controller.
	controller
		createDiagramElement;
		renderDiagramElement.
	diagramController showAllElements.

	poolShape := controller diagramElement.
	poolShape layoutLanes.
	firstLaneController := diagramController controllerForModel: firstLaneModel.
	firstLaneShape := firstLaneController diagramElement roassalShape.
	initialFirstLaneHeight := firstLaneShape height.

	poolShape roassalShape extent: poolShape roassalShape width @ (poolShape roassalShape height + 100).
	poolShape roassalShape announce: (RSExtentChangedEvent new
			 shape: poolShape roassalShape;
			 oldExtent: poolShape roassalShape extent).

	"In Mode A, lanes preserve their configured height rather than scaling proportionally."
	self assert: firstLaneShape height equals: initialFirstLaneHeight
]

{ #category : 'tests' }
OPBPMNPoolControllerTest >> testResizingPoolWidthPreservesFlowNodesDistanceFromLaneLeftEdge [
	| poolModel laneModel taskModel poolShape laneShape taskShape initialDistance laneLeftAfterResize |
	poolModel := OPBPMNPoolModel new name: 'Order Fulfillment'.
	laneModel := OPBPMNLaneModel new name: 'Sales'.
	taskModel := OPBPMNActivityModel new name: 'Process Order'.
	laneModel add: taskModel.
	poolModel addLane: laneModel.
	diagramController model add: poolModel.
	controller model: poolModel.
	diagramController addController: controller.
	controller
		createDiagramElement;
		renderDiagramElement.
	diagramController showAllElements.
	

	poolShape := controller diagramElement.
	laneShape := (diagramController controllerForModel: laneModel) diagramElement.
	taskShape := (diagramController controllerForModel: taskModel) diagramElement.

	initialDistance := taskShape roassalShape position x - (laneShape roassalShape position x - (laneShape roassalShape width / 2)).

	poolShape roassalShape
		extent: (poolShape roassalShape width + 100) @ poolShape roassalShape height;
		translateTo: (poolShape roassalShape position x + 50) @ poolShape roassalShape position y.
	poolShape layoutLanes.

	laneLeftAfterResize := laneShape roassalShape position x - (laneShape roassalShape width / 2).
	self assert: (taskShape roassalShape position x - laneLeftAfterResize) equals: initialDistance
]
