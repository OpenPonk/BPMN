"
Headless UI tests for the BPMN simulation GUI presenter, token color updates, configuration dialog lifecycle, and simulation model command.
"
Class {
	#name : 'OPBPMNSimulationGUITest',
	#superclass : 'OPAbstractUITest',
	#instVars : [
		'openWindowsBefore',
		'rootModel',
		'poolModel',
		'startEvent',
		'activity',
		'editor',
		'diagramController',
		'simulationGui'
	],
	#category : 'OpenPonk-BPMN-Simulation-Tests-Simulation',
	#package : 'OpenPonk-BPMN-Simulation-Tests',
	#tag : 'Simulation'
}

{ #category : 'running' }
OPBPMNSimulationGUITest >> setUp [

	| project diagram projectController plugin endEvent flow1 flow2 |
	super setUp.
	openWindowsBefore := (self currentWorld submorphs select: [ :eachMorph | eachMorph isSystemWindow ]) asIdentitySet.
	rootModel := OPBPMNModel new name: 'Process Model'.
	poolModel := OPBPMNPoolModel new name: 'Main Pool'.
	startEvent := OPBPMNStartEventModel new name: 'Start'.
	activity := OPBPMNActivityModel new name: 'Task'.
	endEvent := OPBPMNEndEventModel new name: 'End'.
	flow1 := OPBPMNFlowModel from: startEvent to: activity.
	flow2 := OPBPMNFlowModel from: activity to: endEvent.
	startEvent addFlow: flow1.
	activity
		addFlow: flow1;
		addFlow: flow2.
	endEvent addFlow: flow2.
	rootModel
		add: poolModel;
		add: startEvent;
		add: activity;
		add: endEvent;
		add: flow1;
		add: flow2.

	project := OPProject named: 'BPMN Simulation GUI Test'.
	project addModel: rootModel.
	diagram := OPOpenPonkDiagram forModelElement: rootModel.
	project addDiagram: diagram.
	projectController := OPProjectController forProject: project.
	plugin := OPPluginRegistry default plugins detect: [ :eachPlugin | eachPlugin isKindOf: OPBPMNPlugin ].
	editor := OPEditor on: plugin.
	diagramController := OPBPMNDiagramController new.
	projectController addDiagramController: diagramController.
	diagramController
		editor: editor;
		canvasPresenter: (OPCanvasPresenter new
				 canvas: RSCanvas new;
				 yourself);
		diagramElement: diagram;
		model: rootModel
]

{ #category : 'running' }
OPBPMNSimulationGUITest >> tearDown [

	(simulationGui isNotNil and: [ simulationGui isOpen ]) ifTrue: [ simulationGui close ].
	self currentWorld submorphs
		select: [ :eachMorph | eachMorph isSystemWindow and: [ (openWindowsBefore includes: eachMorph) not ] ]
		thenDo: [ :eachWindow | eachWindow delete ].
	simulationGui := nil.
	diagramController := nil.
	editor := nil.
	activity := nil.
	startEvent := nil.
	poolModel := nil.
	rootModel := nil.
	openWindowsBefore := nil.
	super tearDown
]

{ #category : 'tests' }
OPBPMNSimulationGUITest >> testActiveNodesUseThickerBorderAndRestoreOnResetAndClose [

	| startShape activityShape originalStartWidth originalActivityWidth expectedActiveColor |
	rootModel elements do: [ :each | diagramController showInDiagramModel: each ].
	startShape := (diagramController controllerForModel: startEvent) roassalShape.
	activityShape := (diagramController controllerForModel: activity) roassalShape.
	originalStartWidth := startShape border width.
	originalActivityWidth := activityShape border width.

	simulationGui := OPBPMNSimulationGUI diagramController: diagramController.
	expectedActiveColor := simulationGui diagramTheme successColor.
	self assert: startShape borderColor equals: expectedActiveColor.
	self assert: startShape border width equals: 3.
	self assert: activityShape border width equals: originalActivityWidth.

	simulationGui session step.
	self assert: startShape border width equals: originalStartWidth.
	self assert: activityShape borderColor equals: expectedActiveColor.
	self assert: activityShape border width equals: 3.

	simulationGui session reset.
	self assert: startShape border width equals: 3.
	self assert: activityShape border width equals: originalActivityWidth.

	simulationGui close.
	self assert: startShape border width equals: originalStartWidth.
	self assert: activityShape border width equals: originalActivityWidth
]

{ #category : 'tests' }
OPBPMNSimulationGUITest >> testButtonItemsAndConfigurationLifecycle [

	| buttonsByLabel windowsCountBefore initialConfiguration theme |
	rootModel elements do: [ :each | diagramController showInDiagramModel: each ].
	simulationGui := OPBPMNSimulationGUI diagramController: diagramController.
	theme := simulationGui diagramTheme.
	self assert: simulationGui simulatorClass identicalTo: OPBPMNSimulator.
	self assert: simulationGui hasConfiguration description: 'BPMN simulation GUI must advertise configuration sidebar'.
	self deny: simulationGui isConfigurationVisible description: 'Configuration sidebar must start collapsed'.
	self assert: (simulationGui buttons collect: #label as: Array) equals: #( 'Play' 'Step' 'Reset' 'Configure' ).
	self assert: simulationGui controlsPresenter showsDelayControl description: 'Step delay control must be shown'.

	buttonsByLabel := (simulationGui buttons collect: [ :eachButton | eachButton label -> eachButton ]) asDictionary.

	(buttonsByLabel at: 'Step') performAction.
	self assert: (simulationGui diagramSimulator simulatorOf: startEvent) bpmnTokens equals: 0.
	self assert: (simulationGui diagramSimulator simulatorOf: activity) bpmnTokens equals: 1.
	self assert: (diagramController controllerForModel: activity) roassalShape borderColor equals: theme successColor.
	self assert: (diagramController controllerForModel: activity) diagramElement borderColor equals: Color black.

	windowsCountBefore := self currentWorld submorphs count: [ :eachMorph | eachMorph isSystemWindow ].
	(buttonsByLabel at: 'Configure') performAction.
	self assert: simulationGui isConfigurationVisible description: 'Configure button must expand embedded sidebar'.
	self assert: (self currentWorld submorphs count: [ :eachMorph | eachMorph isSystemWindow ]) equals: windowsCountBefore.
	initialConfiguration := simulationGui configurationPresenter.
	self assert: initialConfiguration class identicalTo: OPBPMNSimConfigurationGUI.
	self assert: initialConfiguration diagramSimulator identicalTo: simulationGui diagramSimulator.

	(buttonsByLabel at: 'Reset') performAction.
	self assert: (simulationGui diagramSimulator simulatorOf: startEvent) bpmnTokens equals: 1.
	self assert: (simulationGui diagramSimulator simulatorOf: activity) bpmnTokens equals: 0.
	self assert: (diagramController controllerForModel: startEvent) roassalShape borderColor equals: theme successColor.
	self assert: (diagramController controllerForModel: activity) roassalShape borderColor equals: theme inkColor.

	rootModel add: (OPBPMNActivityModel new name: 'Added Task').
	self assert: simulationGui isConfigurationVisible description: 'Open configuration sidebar must stay open across reload'.
	self deny: simulationGui configurationPresenter identicalTo: initialConfiguration.
	self assert: simulationGui configurationPresenter diagramSimulator identicalTo: simulationGui diagramSimulator.

	simulationGui close.
	self assert: (diagramController controllerForModel: startEvent) roassalShape borderColor equals: theme inkColor.
	self assert: simulationGui configurationPresenter identicalTo: nil
]

{ #category : 'tests' }
OPBPMNSimulationGUITest >> testConfigurationSidebarRendersBranchingGatewayAndResetPreservesSelection [

	| gateway branchTaskA branchTaskB flowToGateway flowBranchA flowBranchB buttonsByLabel entry gatewaySimulator branchButtons |
	gateway := OPBPMNGatewayModel new
		           name: 'Decision';
		           type: OPBPMNNodeType Exclusive;
		           yourself.
	branchTaskA := OPBPMNActivityModel new name: 'Option A'.
	branchTaskB := OPBPMNActivityModel new name: 'Option B'.
	flowToGateway := OPBPMNFlowModel from: activity to: gateway.
	flowBranchA := (OPBPMNFlowModel from: gateway to: branchTaskA)
		               name: 'Path A';
		               type: #Default;
		               yourself.
	flowBranchB := (OPBPMNFlowModel from: gateway to: branchTaskB)
		               name: 'Path B';
		               yourself.
	{
		flowToGateway.
		flowBranchA.
		flowBranchB } do: [ :eachFlow |
			eachFlow source addFlow: eachFlow.
			eachFlow target addFlow: eachFlow.
			rootModel add: eachFlow ].
	{
		gateway.
		branchTaskA.
		branchTaskB } do: [ :eachElement | rootModel add: eachElement ].
	rootModel elements do: [ :each | diagramController showInDiagramModel: each ].

	simulationGui := OPBPMNSimulationGUI diagramController: diagramController.
	buttonsByLabel := (simulationGui buttons collect: [ :eachButton | eachButton label -> eachButton ]) asDictionary.
	(buttonsByLabel at: 'Configure') performAction.

	entry := simulationGui configurationPresenter gatewayEntries first.
	gatewaySimulator := entry at: #gateway.
	branchButtons := (entry at: #branches) collect: #value.
	self assert: (entry at: #headerLabel) label equals: 'Decision (Exclusive)'.
	self assert: (branchButtons collect: #label as: Array) equals: #( 'Path A (→ Option A)' 'Path B (→ Option B)' ).

	branchButtons second state: true.
	self assert: gatewaySimulator outgoingActive asArray equals: { (simulationGui diagramSimulator simulatorOf: flowBranchB) }.

	(buttonsByLabel at: 'Step') performAction.
	(buttonsByLabel at: 'Reset') performAction.
	self assert: (simulationGui diagramSimulator simulatorOf: startEvent) bpmnTokens equals: 1.
	self assert: gatewaySimulator outgoingActive asArray equals: { (simulationGui diagramSimulator simulatorOf: flowBranchB) }.
	self assert: branchButtons second state description: 'Reset must keep user-selected branch active in sidebar'
]

{ #category : 'tests' }
OPBPMNSimulationGUITest >> testHighlightColorsAdaptToLightAndDarkThemesAndRefreshLive [

	| startShape activityShape noDiagramGui |
	noDiagramGui := OPBPMNSimulationGUI new.
	noDiagramGui instVarNamed: #diagramController put: OPBPMNDiagramController new.
	self assert: noDiagramGui diagramTheme equals: OPDiagramTheme current.

	rootModel elements do: [ :each | diagramController showInDiagramModel: each ].
	startShape := (diagramController controllerForModel: startEvent) roassalShape.
	activityShape := (diagramController controllerForModel: activity) roassalShape.

	OPDiagramTheme use: OPDiagramTheme light during: [
			simulationGui := OPBPMNSimulationGUI diagramController: diagramController.
			(simulationGui diagramSimulator simulatorOf: activity) bpmnTokens: 2.
			simulationGui updateSimulationVisuals.

			self assert: startShape borderColor equals: OPDiagramTheme light successColor.
			self assert: activityShape borderColor equals: OPDiagramTheme light simulationAccentColor ].

	OPDiagramTheme use: OPDiagramTheme dark during: [
			simulationGui refreshTheme.
			self assert: startShape borderColor equals: OPDiagramTheme dark successColor.
			self assert: activityShape borderColor equals: OPDiagramTheme dark simulationAccentColor ]
]

{ #category : 'tests' }
OPBPMNSimulationGUITest >> testNestedGatewayRemovalTypeChangeAndLaneResizeReactivity [

	| undoManager gateway branchTaskA branchTaskB flowToGateway flowBranchA flowBranchB gatewayViewModel reloadCount |
	gateway := OPBPMNGatewayModel new
		           name: 'Decision';
		           type: OPBPMNNodeType Exclusive;
		           yourself.
	branchTaskA := OPBPMNActivityModel new name: 'Option A'.
	branchTaskB := OPBPMNActivityModel new name: 'Option B'.
	flowToGateway := OPBPMNFlowModel from: activity to: gateway.
	flowBranchA := (OPBPMNFlowModel from: gateway to: branchTaskA)
		               name: 'Path A';
		               type: #Default;
		               yourself.
	flowBranchB := (OPBPMNFlowModel from: gateway to: branchTaskB)
		               name: 'Path B';
		               yourself.
	{
		flowToGateway.
		flowBranchA.
		flowBranchB } do: [ :eachFlow |
			eachFlow source addFlow: eachFlow.
			eachFlow target addFlow: eachFlow.
			rootModel add: eachFlow ].
	poolModel
		add: gateway;
		add: branchTaskA;
		add: branchTaskB.
	diagramController showAllElements.
	undoManager := diagramController undoManager.
	gatewayViewModel := diagramController projectController viewModelRegistry viewModelFor: gateway.

	simulationGui := OPBPMNSimulationGUI diagramController: diagramController.
	simulationGui showConfiguration.
	self assert: simulationGui configurationPresenter gatewayEntries size equals: 1.

	reloadCount := 0.
	simulationGui session onReloaded: [
			reloadCount := reloadCount + 1.
			simulationGui handleReloaded ].

	"Lane height resize does not affect domain model and must not reload simulation"
	undoManager record: OPBPMNChangeLaneHeightsCommand new.
	self assert: reloadCount equals: 0.

	"Nested gateway removal inside pool coalesces into one post-transaction reload with zero ghost gateway"
	undoManager
		inTransactionLabeled: 'Remove Gateway'
		do: [ undoManager execute: (OPRemoveModelElementCommand model: gateway diagramController: diagramController) ].
	self assert: reloadCount equals: 1.
	self
		deny: (simulationGui diagramSimulator elements anySatisfy: [ :each | each model == gateway ])
		description: 'Reloaded BPMN simulator must not retain deleted nested gateway'.
	self assertEmpty: simulationGui configurationPresenter gatewayEntries.

	"Undo restores gateway and configuration entry in one reload"
	undoManager undo.
	self assert: reloadCount equals: 2.
	self assert: simulationGui configurationPresenter gatewayEntries size equals: 1.

	"Changing gateway type from Exclusive to Parallel rebuilds simulator subclass and updates configuration sidebar"
	undoManager execute: (OPPropertyChangeCommand
			 viewModel: gatewayViewModel
			 selector: #type
			 oldValue: OPBPMNNodeType Exclusive
			 newValue: OPBPMNNodeType Parallel).
	self assert: reloadCount equals: 3.
	self assert: (simulationGui diagramSimulator simulatorOf: gateway) class identicalTo: OPBPMNParallelGatewaySimulator.
	self assertEmpty: simulationGui configurationPresenter gatewayEntries.

	undoManager undo.
	self assert: reloadCount equals: 4.
	self assert: (simulationGui diagramSimulator simulatorOf: gateway) class identicalTo: OPBPMNExclusiveGatewaySimulator.
	self assert: simulationGui configurationPresenter gatewayEntries size equals: 1.

	"Stepped session marks stale on nested gateway removal and recovers cleanly via Reset"
	simulationGui session step.
	undoManager
		inTransactionLabeled: 'Remove Gateway After Step'
		do: [ undoManager execute: (OPRemoveModelElementCommand model: gateway diagramController: diagramController) ].
	self assert: simulationGui session isStale description: 'Removing gateway after stepping must mark BPMN session stale'.
	self assert: simulationGui controlsPresenter isStale description: 'Controls presenter must show stale banner'.

	simulationGui session reset.
	self deny: simulationGui session isStale description: 'Resetting stale BPMN session must reload cleanly'.
	self
		deny: (simulationGui diagramSimulator elements anySatisfy: [ :each | each model == gateway ])
		description: 'Reloaded BPMN simulator after Reset must not retain deleted gateway'
]

{ #category : 'tests' }
OPBPMNSimulationGUITest >> testSimulationCommandActivationAndExecution [

	| activation toolContext command |
	activation := OPBPMNSimulationCommand modelMenuActivation.
	self assert: activation class identicalTo: OPModelMenuActivation.

	editor instVarNamed: #diagramController put: diagramController.
	toolContext := CmdSimpleToolContext for: editor.
	command := OPBPMNSimulationCommand new.
	self assert: command defaultMenuItemName equals: 'Simulation'.
	self assert: command defaultMenuIconName equals: #glamorousSpawn.

	command
		readParametersFromContext: toolContext;
		prepareFullExecutionInContext: toolContext;
		execute.

	simulationGui := OPBPMNSimulationGUI allInstances
		                 detect: [ :eachGui | eachGui isOpen and: [ eachGui diagramController == diagramController ] ]
		                 ifNone: [ self fail: 'Executing OPBPMNSimulationCommand must open OPBPMNSimulationGUI' ].
	self assert: simulationGui diagramModel identicalTo: rootModel
]

{ #category : 'tests' }
OPBPMNSimulationGUITest >> testSimulationLayersCleanlyAboveValidationHighlightsInBothCloseOrders [

	| startShape validationHighlighter theme |
	diagramController showAllElements.
	startShape := (diagramController controllerForModel: startEvent) roassalShape.
	theme := diagramController diagramElement diagramTheme.

	validationHighlighter := OPDiagramHighlighter
		                         on: diagramController
		                         layer: #validationSeverity
		                         priority: OPDiagramHighlighter validationSeverityPriority.
	validationHighlighter highlightStrokeOfModel: startEvent color: theme errorColor.
	self assert: startShape borderColor equals: theme errorColor.

	simulationGui := OPBPMNSimulationGUI diagramController: diagramController.
	self assert: startShape borderColor equals: theme successColor.
	self assert: startShape border width equals: 3.

	"Order 1: Clear validation while simulation is open -> simulation stays green width 3, then closing simulation restores ink"
	validationHighlighter clearAll.
	self assert: startShape borderColor equals: theme successColor.
	self assert: startShape border width equals: 3.

	simulationGui close.
	simulationGui := nil.
	self assert: startShape borderColor equals: theme inkColor.
	self assert: startShape border width equals: 1.

	"Order 2: Close simulation while validation is open -> reveals validation error color width 1, then clearing validation restores ink"
	validationHighlighter highlightStrokeOfModel: startEvent color: theme errorColor.
	simulationGui := OPBPMNSimulationGUI diagramController: diagramController.
	self assert: startShape borderColor equals: theme successColor.

	simulationGui close.
	simulationGui := nil.
	self assert: startShape borderColor equals: theme errorColor.
	self assert: startShape border width equals: 1.

	validationHighlighter clearAll.
	self assert: startShape borderColor equals: theme inkColor.
	self assert: startShape border width equals: 1
]

{ #category : 'tests' }
OPBPMNSimulationGUITest >> testUpdateSimulationVisualsHighlightsByTokenCountAndPreservesCustomStrokeColors [

	| poolController startController activityController flowController firstFlow theme |
	rootModel elements do: [ :each | diagramController showInDiagramModel: each ].
	firstFlow := startEvent outgoing first.
	poolController := diagramController controllerForModel: poolModel.
	startController := diagramController controllerForModel: startEvent.
	activityController := diagramController controllerForModel: activity.
	flowController := diagramController controllerForModel: firstFlow.

	activityController roassalShape borderColor: Color blue.
	flowController roassalShape color: Color purple.

	simulationGui := OPBPMNSimulationGUI diagramController: diagramController.
	theme := simulationGui diagramTheme.

	self assert: poolController roassalShape borderColor equals: theme inkColor.
	self assert: startController roassalShape borderColor equals: theme successColor.
	self assert: activityController roassalShape borderColor equals: Color blue.
	self assert: flowController roassalShape color equals: Color purple.

	(simulationGui diagramSimulator simulatorOf: activity) bpmnTokens: 2.
	(simulationGui diagramSimulator simulatorOf: firstFlow) bpmnTokens: 1.
	simulationGui updateSimulationVisuals.
	self assert: activityController roassalShape borderColor equals: theme simulationAccentColor.
	self assert: activityController diagramElement borderColor equals: Color black.
	self assert: flowController roassalShape color equals: theme successColor.

	(simulationGui diagramSimulator simulatorOf: activity) bpmnTokens: 0.
	(simulationGui diagramSimulator simulatorOf: firstFlow) bpmnTokens: 0.
	simulationGui updateSimulationVisuals.
	self assert: activityController roassalShape borderColor equals: Color blue.
	self assert: flowController roassalShape color equals: Color purple.

	simulationGui close.
	self assert: startController roassalShape borderColor equals: theme inkColor
]

{ #category : 'tests' }
OPBPMNSimulationGUITest >> testUpdateSimulationVisualsIgnoresHiddenAndUnrenderedElements [

	| startController unattachedGui |
	unattachedGui := OPBPMNSimulationGUI new.
	unattachedGui updateSimulationVisuals.
	self assert: unattachedGui diagramSimulator identicalTo: nil.
	self assert: unattachedGui diagramTheme equals: OPDiagramTheme current.

	startController := diagramController showInDiagramModel: startEvent.
	simulationGui := OPBPMNSimulationGUI diagramController: diagramController.

	self assert: startController roassalShape borderColor equals: simulationGui diagramTheme successColor.
	self assert: startController diagramElement borderColor equals: Color black.

	startController removeRender.
	(simulationGui diagramSimulator simulatorOf: startEvent) bpmnTokens: 2.
	simulationGui updateSimulationVisuals.
	self assert: startController roassalShape identicalTo: nil.
	self assert: startController diagramElement borderColor equals: Color black
]
