"
Verifies theme-aware rendering, live Light-to-Dark switching, canonical color preservation, and light-theme export across all BPMN diagram shapes.
"
Class {
	#name : 'OPBPMNShapeThemeTest',
	#superclass : 'TestCase',
	#instVars : [
		'canvas'
	],
	#category : 'OpenPonk-BPMN-Tests-DiagramElements',
	#package : 'OpenPonk-BPMN-Tests',
	#tag : 'DiagramElements'
}

{ #category : 'private' }
OPBPMNShapeThemeTest >> renderedLabelColorOf: aLabelShape [

	^ aLabelShape isComposite
		  ifTrue: [ aLabelShape shapes first color ]
		  ifFalse: [ aLabelShape color ]
]

{ #category : 'running' }
OPBPMNShapeThemeTest >> setUp [

	super setUp.
	canvas := RSCanvas new
]

{ #category : 'running' }
OPBPMNShapeThemeTest >> tearDown [

	canvas := nil.
	super tearDown
]

{ #category : 'tests' }
OPBPMNShapeThemeTest >> testCustomLocalStyleFillColorIsPreservedAcrossRerenderAndDarkTheme [

	| customColor activityShape gatewayShape boundaryShape |
	customColor := Color paleGreen.
	activityShape := OPBPMNActivityShape new
		                 modelElement: (OPBPMNActivityModel new name: 'Custom Task');
		                 color: customColor;
		                 yourself.
	gatewayShape := OPBPMNGatewayShape new
		                modelElement: (OPBPMNGatewayModel new name: 'Custom Gateway');
		                color: customColor;
		                yourself.
	boundaryShape := OPBPMNBoundaryEventShape new
		                 modelElement: (OPBPMNBoundaryEventModel new name: 'Custom Boundary');
		                 color: customColor;
		                 yourself.

	OPDiagramTheme use: OPDiagramTheme dark during: [
			| adapted |
			adapted := OPDiagramTheme dark adaptFillColor: customColor.
			{
				activityShape.
				gatewayShape.
				boundaryShape } do: [ :eachShape |
					eachShape renderIn: canvas.
					self assert: eachShape color equals: customColor.
					self assert: eachShape roassalShape color equals: adapted ] ].

	OPDiagramTheme use: OPDiagramTheme light during: [
			{
				activityShape.
				gatewayShape.
				boundaryShape } do: [ :eachShape |
					eachShape removeRender.
					eachShape renderIn: canvas.
					self assert: eachShape color equals: customColor.
					self assert: eachShape roassalShape color equals: customColor ] ]
]

{ #category : 'tests' }
OPBPMNShapeThemeTest >> testFlowMessageFlowDataFlowAndAssociationShapesAdaptAndSwitchThemesLive [

	| sourceShape targetShape annotationShape flowShape messageFlowShape dataFlowShape associationShape edgeLabel |
	OPDiagramTheme use: OPDiagramTheme light during: [
			sourceShape := OPBPMNActivityShape new
				               modelElement: (OPBPMNActivityModel new name: 'A');
				               renderIn: canvas;
				               yourself.
			targetShape := OPBPMNActivityShape new
				               modelElement: (OPBPMNActivityModel new name: 'B');
				               renderIn: canvas;
				               yourself.
			annotationShape := OPBPMNAnnotationShape new
				                   modelElement: (OPBPMNAnnotationModel new text: 'Note');
				                   renderIn: canvas;
				                   yourself.
			flowShape := OPBPMNFlowShape new
				             modelElement: (OPBPMNFlowModel new
						              name: 'Yes';
						              type: 'Conditional';
						              yourself);
				             source: sourceShape;
				             target: targetShape;
				             yourself.
			flowShape createOwnedElementsWithoutController.
			flowShape renderIn: canvas.
			edgeLabel := flowShape ownedElements first.
			edgeLabel renderIn: canvas.

			messageFlowShape := OPBPMNMessageFlowShape new
				                    modelElement: OPBPMNMessageFlowModel new;
				                    source: sourceShape;
				                    target: targetShape;
				                    renderIn: canvas;
				                    yourself.
			dataFlowShape := OPBPMNDataFlowShape new
				                 modelElement: OPBPMNDataFlowModel new;
				                 source: sourceShape;
				                 target: targetShape;
				                 renderIn: canvas;
				                 yourself.
			associationShape := OPBPMNAssociationShape new
				                    modelElement: (OPBPMNAssociationModel new
						                     associationDirection: OPBPMNAssociationModel associationDirectionOne;
						                     yourself);
				                    source: annotationShape;
				                    target: sourceShape;
				                    renderIn: canvas;
				                    yourself.

			self assert: messageFlowShape roassalShape markerEnd shape color equals: OPDiagramTheme light surfaceColor.
			self assert: messageFlowShape roassalShape markerEnd shape border color equals: OPDiagramTheme light inkColor.
			self assert: messageFlowShape roassalShape markerStart shape color equals: OPDiagramTheme light surfaceColor.
			self assert: messageFlowShape roassalShape markerStart shape border color equals: OPDiagramTheme light inkColor ].

	OPDiagramTheme use: OPDiagramTheme dark during: [
			| dark |
			dark := OPDiagramTheme dark.
			{
				flowShape.
				messageFlowShape.
				dataFlowShape.
				associationShape } do: #updateRenderFromTheme.

			self assert: flowShape roassalShape color equals: dark inkColor.
			self assert: flowShape roassalShape markerEnd shape color equals: dark inkColor.
			self assert: flowShape roassalShape markerStart shape color equals: dark inkColor.
			self assert: edgeLabel roassalShape color equals: dark textColor.

			self assert: messageFlowShape roassalShape color equals: dark inkColor.
			self assert: messageFlowShape roassalShape markerEnd shape color equals: dark surfaceColor.
			self assert: messageFlowShape roassalShape markerEnd shape border color equals: dark inkColor.
			self assert: messageFlowShape roassalShape markerStart shape color equals: dark surfaceColor.
			self assert: messageFlowShape roassalShape markerStart shape border color equals: dark inkColor.

			self assert: dataFlowShape roassalShape color equals: dark inkColor.

			self assert: associationShape roassalShape color equals: dark inkColor.
			self assert: associationShape roassalShape markerEnd shape color equals: dark inkColor ]
]

{ #category : 'tests' }
OPBPMNShapeThemeTest >> testLightThemeExportFromDarkCanvasExportsLightShapesAndRestoresDarkCanvas [

	| rootModel activityModel gatewayModel messageFlowModel project projectController diagram diagramController tempPngFile exportedForm activityShape gatewayShape messageFlowShape |
	rootModel := OPBPMNModel new name: 'Export Process'.
	activityModel := OPBPMNActivityModel new
		                 name: 'Task';
		                 type: OPBPMNNodeType User;
		                 yourself.
	gatewayModel := OPBPMNGatewayModel new
		                name: 'Gate';
		                type: OPBPMNNodeType Exclusive;
		                yourself.
	messageFlowModel := OPBPMNMessageFlowModel from: activityModel to: gatewayModel.
	activityModel addFlow: messageFlowModel.
	gatewayModel addFlow: messageFlowModel.
	rootModel
		add: activityModel;
		add: gatewayModel;
		add: messageFlowModel.

	project := OPProject named: 'BPMN Export Theme Test'.
	project addModel: rootModel.
	diagram := OPOpenPonkDiagram forModelElement: rootModel.
	project addDiagram: diagram.
	projectController := OPProjectController forProject: project.
	diagramController := OPBPMNDiagramController new.
	projectController addDiagramController: diagramController.
	diagramController
		canvasPresenter: (OPCanvasPresenter new
				 canvas: RSCanvas new;
				 yourself);
		diagramElement: diagram;
		model: rootModel.

	tempPngFile := FileLocator temp / ('op-bpmn-theme-export-{1}.png' format: { UUID new asString }).
	[
		OPDiagramTheme use: OPDiagramTheme dark during: [
				| dark |
				dark := OPDiagramTheme dark.
				diagramController canvasPresenter refreshTheme.
				diagramController showAllElements.
				activityShape := (diagramController controllerForModel: activityModel) diagramElement.
				gatewayShape := (diagramController controllerForModel: gatewayModel) diagramElement.
				messageFlowShape := (diagramController controllerForModel: messageFlowModel) diagramElement.

				self assert: activityShape roassalShape color equals: (dark adaptFillColor: (Color fromHexString: 'f2f2f2')).
				self assert: (activityShape instVarNamed: #icon) shapes second color equals: dark surfaceColor.

				OPCanvasPNGExporter
					exportSilentlyDiagramController: diagramController
					to: tempPngFile
					zoom: 1.0
					theme: OPDiagramTheme light.

				self assert: tempPngFile exists description: 'Exported BPMN PNG file must exist'.
				exportedForm := PNGReadWriter formFromFileNamed: tempPngFile fullName.
				self
					assert: (exportedForm colorAt: 1 @ 1) luminance > 0.9
					description: 'Light-theme BPMN export from dark canvas must have a light background'.
				self assert: diagramController canvas color equals: dark canvasColor.
				self assert: activityShape roassalShape color equals: (dark adaptFillColor: (Color fromHexString: 'f2f2f2')).
				self assert: gatewayShape roassalShape color equals: (dark adaptFillColor: (Color fromHexString: 'bce2fe')).
				self assert: messageFlowShape roassalShape markerStart shape color equals: dark surfaceColor.
				self assert: (activityShape instVarNamed: #icon) shapes second color equals: dark surfaceColor ] ] ensure: [
		tempPngFile ensureDelete ]
]

{ #category : 'tests' }
OPBPMNShapeThemeTest >> testLiveThemeSwitchPreservesSelectionAndModelBorderUpdatesSurviveHighlight [

	| lightTheme darkTheme activityModel startModel poolModel flowModel activityShape startShape poolShape flowShape activityBorder startBorder activitySelectable poolSelectable flowSelectable |
	lightTheme := OPDiagramTheme light.
	darkTheme := OPDiagramTheme dark.
	activityModel := OPBPMNActivityModel new name: 'Task'.
	startModel := OPBPMNStartEventModel new name: 'Start'.
	poolModel := OPBPMNPoolModel new name: 'Pool'.
	flowModel := OPBPMNFlowModel from: startModel to: activityModel.
	activityShape := nil.
	poolShape := nil.
	flowShape := nil.
	activitySelectable := nil.
	poolSelectable := nil.
	flowSelectable := nil.

	OPDiagramTheme use: lightTheme during: [
			activityShape := (OPBPMNActivityShape forModelElement: activityModel)
				                 renderIn: canvas;
				                 yourself.
			startShape := (OPBPMNStartEventShape forModelElement: startModel)
				              renderIn: canvas;
				              yourself.
			poolShape := (OPBPMNPoolShape forModelElement: poolModel)
				             renderIn: canvas;
				             yourself.
			flowShape := (OPBPMNFlowShape forModelElement: flowModel)
				             source: startShape;
				             target: activityShape;
				             renderIn: canvas;
				             yourself.

			activityBorder := activityShape instVarNamed: #border.
			startBorder := startShape instVarNamed: #border.
			self assert: activityShape roassalShape border identicalTo: activityBorder.
			self assert: startShape roassalShape border identicalTo: startBorder.

			"Highlight stroke on Activity and StartEvent, then toggle model-driven border width & dash"
			(OPRSAppearanceState forShape: activityShape roassalShape)
				setStrokeOfLayerKey: #validation
				priority: 100
				color: lightTheme errorColor
				width: nil.
			(OPRSAppearanceState forShape: startShape roassalShape)
				setStrokeOfLayerKey: #validation
				priority: 100
				color: lightTheme errorColor
				width: nil.
			self assert: activityShape roassalShape border identicalTo: activityBorder.
			self assert: startShape roassalShape border identicalTo: startBorder.

			activityModel isCallActivity: true.
			activityShape updateRenderFromModel.
			self assert: activityShape roassalShape borderColor equals: lightTheme errorColor.
			self assert: activityShape roassalShape border width equals: 5.

			startModel isNonInterrupting: true.
			startShape updateRenderFromModel.
			self assert: startShape roassalShape borderColor equals: lightTheme errorColor.
			self assert: startShape roassalShape border dashArray equals: #( 11 10 ).

			(OPRSAppearanceState forShape: activityShape roassalShape) removeLayerKey: #validation.
			(OPRSAppearanceState forShape: startShape roassalShape) removeLayerKey: #validation.
			self assert: activityShape roassalShape borderColor equals: lightTheme inkColor.
			self assert: activityShape roassalShape border width equals: 5.
			self assert: startShape roassalShape borderColor equals: lightTheme inkColor.
			self assert: startShape roassalShape border dashArray equals: #( 11 10 ).

			"Select shapes in light theme and switch live to dark theme"
			activitySelectable := activityShape roassalShape propertyAt: OPRSSelectable.
			poolSelectable := poolShape roassalShape propertyAt: OPRSSelectable.
			flowSelectable := flowShape roassalShape propertyAt: OPRSSelectable.
			activitySelectable announceHighlight: activityShape roassalShape source: canvas.
			poolSelectable announceHighlight: poolShape roassalShape source: canvas.
			flowSelectable announceHighlight: flowShape roassalShape source: canvas ].

	OPDiagramTheme use: darkTheme during: [
			activityShape updateRenderFromTheme.
			poolShape updateRenderFromTheme.
			flowShape updateRenderFromTheme.

			self assert: activityShape roassalShape borderColor equals: darkTheme selectionColor.
			self assert: poolShape roassalShape borderColor equals: darkTheme selectionColor.
			self assert: flowShape roassalShape color equals: darkTheme selectionColor.

			"strokeColor: updates base without wiping active selection"
			activityShape strokeColor: Color purple.
			poolShape strokeColor: Color purple.
			flowShape strokeColor: Color purple.
			self assert: activityShape roassalShape borderColor equals: darkTheme selectionColor.
			self assert: poolShape roassalShape borderColor equals: darkTheme selectionColor.
			self assert: flowShape roassalShape color equals: darkTheme selectionColor.

			activitySelectable announceUnHightlight: activityShape roassalShape source: canvas.
			poolSelectable announceUnHightlight: poolShape roassalShape source: canvas.
			flowSelectable announceUnHightlight: flowShape roassalShape source: canvas.

			self assert: activityShape roassalShape borderColor equals: (darkTheme adaptStrokeColor: Color purple).
			self assert: poolShape roassalShape borderColor equals: (darkTheme adaptStrokeColor: Color purple).
			self assert: flowShape roassalShape color equals: (darkTheme adaptStrokeColor: Color purple) ]
]

{ #category : 'tests' }
OPBPMNShapeThemeTest >> testNodeShapesAdaptFillBorderLabelsAndInnerIconsAcrossThemes [

	| activity collapsedSubProcess subProcess gateway startEvent intermediateEvent endEvent boundaryEvent dataObject |
	OPDiagramTheme use: OPDiagramTheme light during: [
			activity := OPBPMNActivityShape new
				            modelElement: (OPBPMNActivityModel new
						             name: 'Task';
						             type: OPBPMNNodeType User;
						             yourself);
				            renderIn: canvas;
				            yourself.
			collapsedSubProcess := OPBPMNCollapsedSubProcessShape new
				                       modelElement: (OPBPMNCollapsedSubProcessModel new
						                        name: 'Collapsed';
						                        type: OPBPMNNodeType MarkerLoop;
						                        yourself);
				                       renderIn: canvas;
				                       yourself.
			subProcess := OPBPMNSubProcessShape new
				              modelElement: (OPBPMNSubProcessModel new
						               name: 'Sub';
						               type: OPBPMNNodeType MarkerLoop;
						               yourself);
				              renderIn: canvas;
				              yourself.
			gateway := OPBPMNGatewayShape new
				           modelElement: (OPBPMNGatewayModel new
						            name: 'Decision';
						            type: OPBPMNNodeType Exclusive;
						            yourself);
				           renderIn: canvas;
				           yourself.
			startEvent := OPBPMNStartEventShape new
				              modelElement: (OPBPMNStartEventModel new
						               name: 'Start';
						               type: OPBPMNNodeType Timer;
						               yourself);
				              renderIn: canvas;
				              yourself.
			intermediateEvent := OPBPMNIntermediateEventShape new
				                     modelElement: (OPBPMNIntermediateEventModel new
						                      name: 'Wait';
						                      type: OPBPMNNodeType Timer;
						                      yourself);
				                     renderIn: canvas;
				                     yourself.
			endEvent := OPBPMNEndEventShape new
				            modelElement: (OPBPMNEndEventModel new
						             name: 'End';
						             type: OPBPMNNodeType Terminate;
						             yourself);
				            renderIn: canvas;
				            yourself.
			boundaryEvent := OPBPMNBoundaryEventShape new
				                 modelElement: (OPBPMNBoundaryEventModel new
						                  name: 'Timeout';
						                  type: OPBPMNNodeType Timer;
						                  yourself);
				                 owningElement: activity;
				                 renderIn: canvas;
				                 yourself.
			dataObject := OPBPMNDataObjectShape new
				              modelElement: (OPBPMNDataObjectModel new
						               name: 'Order';
						               type: OPBPMNNodeType DataObject;
						               yourself);
				              renderIn: canvas;
				              yourself.

			self assert: activity roassalShape color equals: (Color fromHexString: 'f2f2f2').
			self assert: gateway roassalShape color equals: (Color fromHexString: 'bce2fe').
			self assert: boundaryEvent roassalShape color equals: (Color fromHexString: 'fdd2d2').
			self assert: activity roassalShape borderColor equals: OPDiagramTheme light inkColor.
			self assert: (intermediateEvent instVarNamed: #innerCircle) borderColor equals: OPDiagramTheme light inkColor.
			self assert: (boundaryEvent instVarNamed: #innerCircle) borderColor equals: OPDiagramTheme light inkColor.
			self deny: dataObject roassalShape hasBorder description: 'Default DataObject composite must not gain a border' ].

	OPDiagramTheme use: OPDiagramTheme dark during: [
			| dark |
			dark := OPDiagramTheme dark.
			{
				activity.
				collapsedSubProcess.
				subProcess.
				gateway.
				startEvent.
				intermediateEvent.
				endEvent.
				boundaryEvent.
				dataObject } do: #updateRenderFromTheme.

			self assert: activity roassalShape color equals: (dark adaptFillColor: (Color fromHexString: 'f2f2f2')).
			self assert: activity color equals: (Color fromHexString: 'f2f2f2').
			self assert: activity localStyle identicalTo: nil.
			self assert: activity roassalShape borderColor equals: dark inkColor.
			self assert: (self renderedLabelColorOf: (activity instVarNamed: #labeled) labelShape) equals: dark textColor.
			self assert: (activity instVarNamed: #icon) shapes second color equals: dark surfaceColor.

			self assert: collapsedSubProcess roassalShape color equals: (dark adaptFillColor: (Color fromHexString: 'f2f2f2')).
			self assert: (collapsedSubProcess instVarNamed: #subprocessIcon) shapes second color equals: dark surfaceColor.
			self assert: (collapsedSubProcess instVarNamed: #subprocessIcon) shapes second border color equals: dark inkColor.

			self assert: subProcess roassalShape borderColor equals: dark inkColor.
			self assert: (self renderedLabelColorOf: (subProcess instVarNamed: #labeled) labelShape) equals: dark textColor.

			self assert: gateway roassalShape color equals: (dark adaptFillColor: (Color fromHexString: 'bce2fe')).
			self assert: gateway color equals: (Color fromHexString: 'bce2fe').
			self assert: gateway roassalShape borderColor equals: dark inkColor.
			self assert: (gateway roassalShape propertyAt: #RSLabeled) color equals: dark textColor.

			self assert: startEvent roassalShape borderColor equals: dark inkColor.
			self assert: (startEvent roassalShape propertyAt: #RSLabeled) color equals: dark textColor.

			self assert: intermediateEvent roassalShape borderColor equals: dark inkColor.
			self assert: (intermediateEvent instVarNamed: #innerCircle) borderColor equals: dark inkColor.
			self assert: (intermediateEvent roassalShape propertyAt: #RSLabeled) color equals: dark textColor.

			self assert: endEvent roassalShape borderColor equals: dark inkColor.
			self assert: (endEvent instVarNamed: #icon) shapes second color equals: dark inkColor.

			self assert: boundaryEvent roassalShape color equals: (dark adaptFillColor: (Color fromHexString: 'fdd2d2')).
			self assert: boundaryEvent roassalShape borderColor equals: dark inkColor.
			self assert: (boundaryEvent instVarNamed: #innerCircle) borderColor equals: dark inkColor.
			self assert: (boundaryEvent roassalShape propertyAt: #RSLabeled) color equals: dark textColor.

			self deny: dataObject roassalShape hasBorder description: 'Theme refresh must not add a border to default DataObject'.
			self assert: (self renderedLabelColorOf: (dataObject instVarNamed: #labeled) labelShape) equals: dark textColor.
			self assert: (dataObject instVarNamed: #icon) shapes second color equals: dark surfaceColor.
			self assert: (dataObject instVarNamed: #icon) shapes second border color equals: dark inkColor ]
]

{ #category : 'tests' }
OPBPMNShapeThemeTest >> testPoolLaneAndAnnotationShapesAdaptAndSwitchThemesLive [

	| poolModel lane1Model lane2Model poolShape lane1Shape lane2Shape annotationShape selectable1 |
	poolModel := OPBPMNPoolModel new name: 'Company'.
	lane1Model := OPBPMNLaneModel new name: 'Sales'.
	lane2Model := OPBPMNLaneModel new name: 'Support'.
	poolModel
		addLane: lane1Model;
		addLane: lane2Model.

	OPDiagramTheme use: OPDiagramTheme light during: [
			poolShape := OPBPMNPoolShape new
				             modelElement: poolModel;
				             bounds: (OPNodeBounds withPosition: 0 @ 0 extent: 600 @ 400);
				             renderIn: canvas;
				             yourself.
			lane1Shape := OPBPMNLaneShape in: poolShape forModelElement: lane1Model.
			lane2Shape := OPBPMNLaneShape in: poolShape forModelElement: lane2Model.
			lane1Shape renderIn: canvas.
			lane2Shape renderIn: canvas.
			poolShape layoutLanes.

			selectable1 := lane1Shape roassalShape propertyAt: OPRSSelectable.
			selectable1 doHighlight: lane1Shape roassalShape.

			annotationShape := OPBPMNAnnotationShape new
				                   modelElement: (OPBPMNAnnotationModel new
						                    text: 'Important note';
						                    yourself);
				                   renderIn: canvas;
				                   yourself.

			self assert: poolShape roassalShape borderColor equals: OPDiagramTheme light inkColor.
			self assert: (poolShape instVarNamed: #nameAreaSeparator) color equals: OPDiagramTheme light inkColor.
			self assert: (poolShape instVarNamed: #nameLabel) color equals: OPDiagramTheme light textColor.
			self assert: lane1Shape laneSeparator color equals: OPDiagramTheme light inkColor.
			self assert: lane2Shape laneSeparator color equals: Color transparent.
			self assert: lane1Shape separatorHandle color equals: OPDiagramTheme light handleFillColor.
			self assert: lane1Shape separatorHandle border color equals: OPDiagramTheme light handleBorderColor.
			self assert: (annotationShape instVarNamed: #borderLine) color equals: OPDiagramTheme light inkColor.
			self
				assert: (self renderedLabelColorOf: (annotationShape instVarNamed: #labeled) labelShape)
				equals: OPDiagramTheme light textColor ].

	OPDiagramTheme use: OPDiagramTheme dark during: [
			| dark |
			dark := OPDiagramTheme dark.
			poolShape updateRenderFromTheme.
			annotationShape updateRenderFromTheme.

			self assert: poolShape roassalShape borderColor equals: dark inkColor.
			self assert: (poolShape instVarNamed: #nameAreaSeparator) color equals: dark inkColor.
			self assert: (poolShape instVarNamed: #nameLabel) color equals: dark textColor.
			self assert: (lane1Shape instVarNamed: #nameLabel) color equals: dark textColor.
			self assert: lane1Shape laneSeparator color equals: dark inkColor.
			self assert: lane2Shape laneSeparator color equals: Color transparent.
			self assert: lane1Shape separatorHandle color equals: dark handleFillColor.
			self assert: lane1Shape separatorHandle border color equals: dark handleBorderColor.
			self assert: (annotationShape instVarNamed: #borderLine) color equals: dark inkColor.
			self assert: (self renderedLabelColorOf: (annotationShape instVarNamed: #labeled) labelShape) equals: dark textColor ]
]

{ #category : 'tests' }
OPBPMNShapeThemeTest >> testUnrenderedThemeGuardsAndCustomStrokeUpdates [

	| activity dataObject collapsedSubProcess pool lane annotation flow association |
	activity := OPBPMNActivityShape new modelElement: (OPBPMNActivityModel new name: 'Task').
	collapsedSubProcess := OPBPMNCollapsedSubProcessShape new modelElement: (OPBPMNCollapsedSubProcessModel new name: 'Collapsed').
	pool := OPBPMNPoolShape new modelElement: (OPBPMNPoolModel new name: 'Pool').
	lane := OPBPMNLaneShape new modelElement: (OPBPMNLaneModel new name: 'Lane').
	annotation := OPBPMNAnnotationShape new modelElement: (OPBPMNAnnotationModel new text: 'Note').
	flow := OPBPMNFlowShape new modelElement: (OPBPMNFlowModel new type: 'Normal').
	association := OPBPMNAssociationShape new modelElement: OPBPMNAssociationModel new.

	{
		activity.
		collapsedSubProcess.
		pool.
		lane.
		annotation.
		flow.
		association } do: [ :eachShape |
			eachShape updateRenderFromTheme.
			self deny: eachShape isRendered description: 'updateRenderFromTheme on unrendered shape must remain unrendered' ].

	collapsedSubProcess updateIcon.
	self deny: collapsedSubProcess isRendered description: 'updateIcon on unrendered collapsed subprocess must remain unrendered'.

	activity strokeColor: Color blue.
	self assert: activity borderColor equals: Color blue.

	OPDiagramTheme use: OPDiagramTheme light during: [
			activity renderIn: canvas.
			self assert: activity roassalShape borderColor equals: Color blue.
			activity strokeColor: Color red.
			self assert: activity roassalShape borderColor equals: Color red.

			dataObject := OPBPMNDataObjectShape new
				              modelElement: (OPBPMNDataObjectModel new name: 'Doc');
				              renderIn: canvas;
				              yourself.
			dataObject strokeColor: Color blue.
			self assert: dataObject roassalShape borderColor equals: Color blue ].

	OPDiagramTheme use: OPDiagramTheme dark during: [
			activity updateRenderFromTheme.
			dataObject updateRenderFromTheme.
			self assert: activity roassalShape borderColor equals: (OPDiagramTheme dark adaptStrokeColor: Color red).
			self assert: dataObject roassalShape borderColor equals: (OPDiagramTheme dark adaptStrokeColor: Color blue) ]
]

{ #category : 'tests' }
OPBPMNShapeThemeTest >> testUpdateRenderFromSelfPreservesActiveFillHighlight [

	| project bpmnModel activity diagram projectController diagramController activityElement activityShape highlighter |
	bpmnModel := OPBPMNModel new
		             name: 'Fill Highlight Process';
		             yourself.
	activity := OPBPMNActivityModel new
		            name: 'Task';
		            yourself.
	bpmnModel add: activity.
	project := OPProject named: 'BPMN Fill Highlight Test'.
	project addModel: bpmnModel.
	diagram := OPOpenPonkDiagram forModelElement: bpmnModel.
	project addDiagram: diagram.
	projectController := OPProjectController forProject: project.
	diagramController := OPBPMNDiagramController new.
	projectController addDiagramController: diagramController.
	diagramController
		canvasPresenter: OPHeadlessCanvasPresenter new;
		diagramElement: diagram;
		model: bpmnModel.
	diagramController showAllElements.

	activityElement := (diagramController controllerForModel: activity) diagramElement.
	activityShape := activityElement roassalShape.
	highlighter := OPDiagramHighlighter on: diagramController layer: #testFill priority: OPDiagramHighlighter defaultPriority.
	[
		highlighter highlightFillOfModel: activity color: Color yellow.
		self assert: activityShape color equals: Color yellow.

		activityElement updateRenderFromSelf.
		self assert: activityShape color equals: Color yellow.

		highlighter clearAll.
		self assert: activityShape color equals: activityElement renderedFillColor ] ensure: [ highlighter clearAll ]
]
