"
Integration tests verifying interactive creation, anchor rendering, hide/show cascades, model deletion cascades, Undo/Redo, and diagram reopening for BPMN associations attached to sequence flows and message flows.
"
Class {
	#name : 'OPBPMNFlowAssociationIntegrationTest',
	#superclass : 'TestCase',
	#instVars : [
		'project',
		'model',
		'diagram',
		'undoManager',
		'projectController',
		'diagramController'
	],
	#category : 'OpenPonk-BPMN-Tests-Controllers',
	#package : 'OpenPonk-BPMN-Tests',
	#tag : 'Controllers'
}

{ #category : 'private' }
OPBPMNFlowAssociationIntegrationTest >> createAssociationFrom: aSourceController at: aSourcePoint to: aTargetController at: aTargetPoint [

	| associationController |
	associationController := OPBPMNAssociationController new.
	associationController diagramController: diagramController.
	aSourceController addAsSourceFor: associationController onPosition: aSourcePoint.
	aTargetController addAsTargetFor: associationController onPosition: aTargetPoint.
	^ associationController
]

{ #category : 'private' }
OPBPMNFlowAssociationIntegrationTest >> openFreshDiagramControllerFor: aDiagram [

	| reopenedController |
	reopenedController := OPBPMNDiagramController new.
	projectController addDiagramController: reopenedController.
	reopenedController
		canvasPresenter: (OPHeadlessCanvasPresenter new
				 canvas: RSCanvas new;
				 yourself);
		diagramElement: aDiagram;
		model: model.
	reopenedController diagramFocused.
	^ reopenedController
]

{ #category : 'running' }
OPBPMNFlowAssociationIntegrationTest >> setUp [

	super setUp.
	project := OPProject named: 'BPMNFlowAssociationTest'.
	model := OPBPMNModel named: 'Process'.
	project addModel: model.
	diagram := OPOpenPonkDiagram forModelElement: model.
	project addDiagram: diagram.
	undoManager := OPUndoManager new.
	projectController := OPProjectController forProject: project.
	projectController instVarNamed: #undoManager put: undoManager.
	diagramController := OPBPMNDiagramController new.
	projectController addDiagramController: diagramController.
	diagramController
		canvasPresenter: (OPHeadlessCanvasPresenter new
				 canvas: RSCanvas new;
				 yourself);
		diagramElement: diagram;
		model: model.
	diagramController showAllElements
]

{ #category : 'running' }
OPBPMNFlowAssociationIntegrationTest >> tearDown [

	diagramController := nil.
	projectController := nil.
	diagram := nil.
	project := nil.
	model := nil.
	undoManager := nil.
	super tearDown
]

{ #category : 'tests' }
OPBPMNFlowAssociationIntegrationTest >> testHideAndDeleteHostFlowCascadeAndUndoRedoCleanly [

	| taskA taskB annotation dataObject sequenceFlow flowController annotationController dataObjectController flowToNote noteAssociation dataAssociation hideCommand removeCommand |
	taskA := OPBPMNActivityModel new name: 'Task A'.
	taskB := OPBPMNActivityModel new name: 'Task B'.
	annotation := OPBPMNAnnotationModel new text: 'Note'.
	dataObject := OPBPMNDataObjectModel new name: 'Order'.
	model
		add: taskA;
		add: taskB;
		add: annotation;
		add: dataObject.
	sequenceFlow := OPBPMNFlowModel from: taskA to: taskB.
	taskA addFlow: sequenceFlow.
	taskB addFlow: sequenceFlow.

	diagramController showAllElements.
	flowController := diagramController controllerForModel: sequenceFlow.
	annotationController := diagramController controllerForModel: annotation.
	dataObjectController := diagramController controllerForModel: dataObject.

	flowToNote := self
		              createAssociationFrom: flowController
		              at: nil
		              to: annotationController
		              at: nil.
	noteAssociation := flowToNote model.
	dataAssociation := (self
		                    createAssociationFrom: dataObjectController
		                    at: nil
		                    to: flowController
		                    at: nil) model.

	hideCommand := OPHideDiagramElementCommand model: sequenceFlow diagramController: diagramController.
	undoManager inTransaction: [ undoManager execute: hideCommand ].

	self deny: (diagramController hasControllerForModel: sequenceFlow) description: 'Hiding host flow must remove flow controller'.
	self
		deny: (diagramController hasControllerForModel: noteAssociation)
		description: 'Hiding host flow must cascade to Flow->Annotation association'.
	self
		deny: (diagramController hasControllerForModel: dataAssociation)
		description: 'Hiding host flow must cascade to DataObject->Flow association'.

	undoManager undo.
	self assert: (diagramController hasControllerForModel: sequenceFlow) description: 'Undo hide must restore host flow'.
	self
		assert: (diagramController hasControllerForModel: noteAssociation)
		description: 'Undo hide must restore Flow->Annotation association'.
	self
		assert: (diagramController hasControllerForModel: dataAssociation)
		description: 'Undo hide must restore DataObject->Flow association'.

	removeCommand := OPRemoveModelElementCommand model: sequenceFlow projectController: projectController.
	undoManager inTransaction: [ undoManager execute: removeCommand ].

	self deny: (diagramController hasControllerForModel: sequenceFlow) description: 'Deleting host flow must remove flow controller'.
	self
		deny: (diagramController hasControllerForModel: noteAssociation)
		description: 'Deleting host flow must cascade to Flow->Annotation association'.
	self
		deny: (diagramController hasControllerForModel: dataAssociation)
		description: 'Deleting host flow must cascade to DataObject->Flow association'.
	self assertEmpty: annotation associations.
	self assertEmpty: dataObject associations.

	undoManager undo.
	self assert: (diagramController hasControllerForModel: sequenceFlow) description: 'Undo delete must restore host flow'.
	self
		assert: (diagramController hasControllerForModel: noteAssociation)
		description: 'Undo delete must restore Flow->Annotation association'.
	self
		assert: (diagramController hasControllerForModel: dataAssociation)
		description: 'Undo delete must restore DataObject->Flow association'.
	self assertCollection: sequenceFlow associations hasSameElements: {
			noteAssociation.
			dataAssociation }.

	undoManager redo.
	self deny: (diagramController hasControllerForModel: sequenceFlow) description: 'Redo delete must remove host flow again'.
	self
		deny: (diagramController hasControllerForModel: noteAssociation)
		description: 'Redo delete must remove Flow->Annotation association again'.
	self
		deny: (diagramController hasControllerForModel: dataAssociation)
		description: 'Redo delete must remove DataObject->Flow association again'
]

{ #category : 'tests' }
OPBPMNFlowAssociationIntegrationTest >> testInteractiveCreationAndReopenForAllFlowAssociationCombinations [

	| poolA poolB taskA taskB annotationA annotationB annotationMessage dataObject sequenceFlow messageFlow flowController messageFlowController annotationAController annotationBController annotationMessageController dataObjectController flowPointA flowPointB flowPointData messagePoint assocAtoFlow assocFlowToB assocDataToFlow assocMessageToNote reopenedController |
	poolA := OPBPMNPoolModel new name: 'Pool A'.
	poolB := OPBPMNPoolModel new name: 'Pool B'.
	taskA := OPBPMNActivityModel new name: 'Task A'.
	taskB := OPBPMNActivityModel new name: 'Task B'.
	annotationA := OPBPMNAnnotationModel new text: 'From Note'.
	annotationB := OPBPMNAnnotationModel new text: 'To Note'.
	annotationMessage := OPBPMNAnnotationModel new text: 'Message Note'.
	dataObject := OPBPMNDataObjectModel new name: 'Order'.
	poolA
		add: taskA;
		add: taskB;
		add: annotationA;
		add: annotationB;
		add: dataObject.
	model
		add: poolA;
		add: poolB;
		add: annotationMessage.
	sequenceFlow := OPBPMNFlowModel from: taskA to: taskB.
	taskA addFlow: sequenceFlow.
	taskB addFlow: sequenceFlow.
	messageFlow := OPBPMNMessageFlowModel from: taskA to: poolB.
	taskA addFlow: messageFlow.
	poolB addFlow: messageFlow.

	diagramController showAllElements.
	(diagramController controllerForModel: taskA) roassalShape translateTo: 100 @ 100.
	(diagramController controllerForModel: taskB) roassalShape translateTo: 300 @ 100.
	(diagramController controllerForModel: poolB) roassalShape translateTo: 200 @ 300.

	flowController := diagramController controllerForModel: sequenceFlow.
	messageFlowController := diagramController controllerForModel: messageFlow.
	annotationAController := diagramController controllerForModel: annotationA.
	annotationBController := diagramController controllerForModel: annotationB.
	annotationMessageController := diagramController controllerForModel: annotationMessage.
	dataObjectController := diagramController controllerForModel: dataObject.

	flowPointA := OPRSEdgeEndpointAnchor pointOn: flowController roassalShape atBalance: 0.25.
	flowPointB := OPRSEdgeEndpointAnchor pointOn: flowController roassalShape atBalance: 0.75.
	flowPointData := OPRSEdgeEndpointAnchor pointOn: flowController roassalShape atBalance: 0.5.
	messagePoint := OPRSEdgeEndpointAnchor pointOn: messageFlowController roassalShape atBalance: 0.4.

	assocAtoFlow := self
		                createAssociationFrom: annotationAController
		                at: nil
		                to: flowController
		                at: flowPointA.
	assocFlowToB := self
		                createAssociationFrom: flowController
		                at: flowPointB
		                to: annotationBController
		                at: nil.
	assocDataToFlow := self
		                   createAssociationFrom: dataObjectController
		                   at: nil
		                   to: flowController
		                   at: flowPointData.
	assocMessageToNote := self
		                      createAssociationFrom: messageFlowController
		                      at: messagePoint
		                      to: annotationMessageController
		                      at: nil.

	self assert: assocAtoFlow diagramElement target identicalTo: flowController diagramElement.
	self assert: assocAtoFlow diagramElement targetAnchorBalance closeTo: 0.25 precision: 0.05.
	self assert: assocFlowToB diagramElement source identicalTo: flowController diagramElement.
	self assert: assocFlowToB diagramElement sourceAnchorBalance closeTo: 0.75 precision: 0.05.
	self assert: assocDataToFlow diagramElement target identicalTo: flowController diagramElement.
	self assert: assocDataToFlow diagramElement targetAnchorBalance closeTo: 0.5 precision: 0.05.
	self assert: assocMessageToNote diagramElement source identicalTo: messageFlowController diagramElement.
	self assert: assocMessageToNote diagramElement sourceAnchorBalance closeTo: 0.4 precision: 0.05.

	diagram removeRender.
	projectController removeDiagramController: diagramController.
	reopenedController := self openFreshDiagramControllerFor: diagram.

	self
		assert: (reopenedController hasControllerForModel: assocAtoFlow model)
		description: 'Reopened diagram must restore Annotation->SequenceFlow association'.
	self
		assert: (reopenedController hasControllerForModel: assocFlowToB model)
		description: 'Reopened diagram must restore SequenceFlow->Annotation association'.
	self
		assert: (reopenedController hasControllerForModel: assocDataToFlow model)
		description: 'Reopened diagram must restore DataObject->SequenceFlow association'.
	self
		assert: (reopenedController hasControllerForModel: assocMessageToNote model)
		description: 'Reopened diagram must restore MessageFlow->Annotation association'.
	self
		assert: (reopenedController controllerForModel: assocAtoFlow model) diagramElement isAttachedToEdge
		description: 'Restored association must remain edge-anchored'
]
