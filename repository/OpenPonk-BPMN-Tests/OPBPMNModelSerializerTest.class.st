"
Persistence and serializer version-gating tests for BPMN STON models with and without flow-attached associations, including v2/v3 export versioning and legacy v1/v2 deserialization compatibility.
"
Class {
	#name : 'OPBPMNModelSerializerTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-BPMN-Tests-Plugin',
	#package : 'OpenPonk-BPMN-Tests',
	#tag : 'Plugin'
}

{ #category : 'tests' }
OPBPMNModelSerializerTest >> testFlowAttachedAssociationExportsVersion3AndRoundtripsAndRevertsToVersion2 [

	| bpmnModel taskA taskB annotation flow association project projectController diagram diagramController plugin mementoSerializer folderV3 modelExportInfo diagramExportInfo loadedMemento loadedFlow loadedAssociation loadedDiagram loadedAssociationShape folderV2 v2ModelExportInfo |
	bpmnModel := OPBPMNModel named: 'Annotated Flow Process'.
	taskA := OPBPMNActivityModel new name: 'Task A'.
	taskB := OPBPMNActivityModel new name: 'Task B'.
	annotation := OPBPMNAnnotationModel new text: 'Flow Note'.
	bpmnModel
		add: taskA;
		add: taskB;
		add: annotation.
	flow := OPBPMNFlowModel from: taskA to: taskB.
	taskA addFlow: flow.
	taskB addFlow: flow.
	association := OPBPMNAssociationModel from: annotation to: flow.
	annotation addAssociation: association.
	flow addAssociation: association.

	project := OPProject named: 'BPMNVersion3Roundtrip'.
	project addModel: bpmnModel.
	diagram := OPOpenPonkDiagram forModelElement: bpmnModel.
	project addDiagram: diagram.
	projectController := OPProjectController forProject: project.
	diagramController := OPBPMNDiagramController new.
	projectController addDiagramController: diagramController.
	diagramController
		canvasPresenter: (OPHeadlessCanvasPresenter new
				 canvas: RSCanvas new;
				 yourself);
		diagramElement: diagram;
		model: bpmnModel.
	diagramController showAllElements.
	(diagramController controllerForModel: association) diagramElement targetAnchorBalance: 0.35.

	plugin := OPBPMNPlugin new.
	mementoSerializer := OPMementoDirectorySerializer forPlugin: plugin.
	folderV3 := FileSystem memory / 'bpmn-v3-export'.
	mementoSerializer saveMemento: (OPMemento model: bpmnModel diagrams: { diagram }) to: folderV3.

	modelExportInfo := folderV3 / 'model' / OPExportInfo fileName readStreamDo: [ :stream |
		                   (NeoJSONReader on: stream) nextAs: OPExportInfo ].
	diagramExportInfo := folderV3 / 'diagrams' / OPExportInfo fileName readStreamDo: [ :stream |
		                     (NeoJSONReader on: stream) nextAs: OPExportInfo ].
	self assert: modelExportInfo version equals: 3.
	self assert: diagramExportInfo version equals: 3.

	loadedMemento := mementoSerializer loadMementoFrom: folderV3.
	loadedFlow := loadedMemento model allElements detect: [ :each | each isKindOf: OPBPMNFlowModel ].
	self assert: loadedFlow associations size equals: 1.
	loadedAssociation := loadedFlow associations first.
	self assert: loadedAssociation target identicalTo: loadedFlow.
	self assert: loadedAssociation source associations first identicalTo: loadedAssociation.

	loadedDiagram := loadedMemento diagrams first.
	loadedAssociationShape := loadedDiagram allOwnedElements detect: [ :each | each isKindOf: OPBPMNAssociationShape ].
	self assert: loadedAssociationShape targetAnchorBalance closeTo: 0.35 precision: 0.001.

	annotation remove: association.
	folderV2 := FileSystem memory / 'bpmn-reverted-v2-export'.
	mementoSerializer saveMemento: (OPMemento model: bpmnModel diagrams: #(  )) to: folderV2.
	v2ModelExportInfo := folderV2 / 'model' / OPExportInfo fileName readStreamDo: [ :stream |
		                     (NeoJSONReader on: stream) nextAs: OPExportInfo ].
	self assert: v2ModelExportInfo version equals: 2
]

{ #category : 'tests' }
OPBPMNModelSerializerTest >> testMaterializingLegacyV2BpmnStonWithoutFlowAssociationsSlotSucceeds [

	| bpmnModel taskA taskB flow plugin serializer legacySton loadedModel loadedFlow |
	bpmnModel := OPBPMNModel named: 'Legacy V2 Process'.
	taskA := OPBPMNActivityModel new name: 'Task A'.
	taskB := OPBPMNActivityModel new name: 'Task B'.
	bpmnModel
		add: taskA;
		add: taskB.
	flow := OPBPMNFlowModel from: taskA to: taskB.
	taskA addFlow: flow.
	taskB addFlow: flow.

	plugin := OPBPMNPlugin new.
	serializer := plugin modelSerializerClass new.
	legacySton := serializer serializeModel: bpmnModel.
	loadedModel := serializer materializeModelFromString: legacySton.
	loadedFlow := loadedModel allElements detect: [ :each | each isKindOf: OPBPMNFlowModel ].

	self assertEmpty: loadedFlow associations.
	self assertEmpty: loadedFlow incoming.
	self assertEmpty: loadedFlow outgoing.
	self assertEmpty: loadedFlow relatedElements
]

{ #category : 'tests' }
OPBPMNModelSerializerTest >> testPlainBpmnModelExportsVersion2WithoutFlowAssociationsKey [

	| bpmnModel taskA taskB flow plugin serializer mementoSerializer folder modelExportInfo flowSton |
	bpmnModel := OPBPMNModel named: 'Plain Process'.
	taskA := OPBPMNActivityModel new name: 'Task A'.
	taskB := OPBPMNActivityModel new name: 'Task B'.
	bpmnModel
		add: taskA;
		add: taskB.
	flow := OPBPMNFlowModel from: taskA to: taskB.
	taskA addFlow: flow.
	taskB addFlow: flow.

	plugin := OPBPMNPlugin new.
	self assert: plugin modelSerializerClass identicalTo: OPBPMNModelSerializer.
	serializer := plugin modelSerializerClass new.
	self assert: (serializer exportVersionForModel: bpmnModel) equals: 2.

	mementoSerializer := OPMementoDirectorySerializer forPlugin: plugin.
	folder := FileSystem memory / 'bpmn-v2-export'.
	mementoSerializer saveMemento: (OPMemento model: bpmnModel diagrams: #(  )) to: folder.

	modelExportInfo := folder / 'model' / OPExportInfo fileName readStreamDo: [ :stream |
		                   (NeoJSONReader on: stream) nextAs: OPExportInfo ].
	self assert: modelExportInfo version equals: 2.

	flowSton := serializer serializeModel: (OPBPMNFlowModel new
			             name: 'Standalone';
			             yourself).
	self
		deny: (flowSton includesSubstring: '#associations')
		description: 'Plain BPMN flow without associations must omit #associations key for v2 compatibility'
]
