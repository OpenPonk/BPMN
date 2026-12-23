"
Tests headless validation UI highlighting, highlight removal, inspector table and documentation presentations, and model menu validation commands while cleaning up any opened system windows.
"
Class {
	#name : 'OPBPMNValidationUITest',
	#superclass : 'TestCase',
	#instVars : [
		'model',
		'project',
		'projectController',
		'diagramController',
		'windowsBefore'
	],
	#category : 'OpenPonk-BPMN-Validation-Tests-Commands',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Commands'
}

{ #category : 'running' }
OPBPMNValidationUITest >> setUp [

	super setUp.
	windowsBefore := (self currentWorld submorphs select: [ :eachMorph | eachMorph isSystemWindow ]) asIdentitySet.
	model := OPBPMNModel new.
	project := OPProject new.
	project addModel: model.
	projectController := OPProjectController forProject: project.
	diagramController := OPBPMNDiagramController new.
	projectController addDiagramController: diagramController.
	diagramController
		canvasPresenter: (OPCanvasPresenter new
				 canvas: RSCanvas new;
				 yourself);
		diagramElement: (OPOpenPonkDiagram forModelElement: model);
		model: model
]

{ #category : 'running' }
OPBPMNValidationUITest >> tearDown [

	OPValidationRegistry default closeAll.
	OPValidationRegistry resetDefault.
	OPValidationSettings resetDefault.
	windowsBefore ifNotNil: [
			self currentWorld submorphs copy
				select: [ :eachMorph | eachMorph isSystemWindow and: [ (windowsBefore includes: eachMorph) not ] ]
				thenDo: #delete ].
	diagramController := nil.
	projectController := nil.
	project := nil.
	model := nil.
	windowsBefore := nil.
	super tearDown
]

{ #category : 'tests' }
OPBPMNValidationUITest >> testRemoveValidationHighlightsCommandActivationAndExecute [

	| activity dataObject editorDouble validateCommand removeCommand activation activityShape dataObjectShape theme |
	activity := OPBPMNActivityModel new name: 'Highlighted Task'.
	dataObject := OPBPMNDataObjectModel new name: 'Data'.
	model
		add: activity;
		add: dataObject.
	diagramController showAllElements.
	theme := diagramController diagramElement diagramTheme.
	activityShape := (diagramController controllerForModel: activity) diagramElement.
	dataObjectShape := (diagramController controllerForModel: dataObject) diagramElement.

	editorDouble := Mock new.
	editorDouble stub diagramController willReturn: diagramController.
	validateCommand := OPBPMNValidateModelCommand new.
	validateCommand prepareFullExecutionInContext: editorDouble.
	validateCommand execute.
	self assert: activityShape roassalShape borderColor equals: theme errorColor.
	self assert: dataObjectShape roassalShape borderColor equals: theme warningColor.

	activation := OPBPMNRemoveValidationHighlightsCommand modelMenuActivation.
	self assert: activation class identicalTo: OPModelMenuActivation.

	removeCommand := OPBPMNRemoveValidationHighlightsCommand new.
	self assert: removeCommand defaultMenuItemName equals: 'Remove highlights'.
	removeCommand prepareFullExecutionInContext: editorDouble.
	removeCommand execute.

	self assert: activityShape roassalShape borderColor equals: theme inkColor.
	self
		deny: dataObjectShape roassalShape hasBorder
		description: 'Clearing highlights must restore DataObject composite to noBorder'.
	self assert: dataObjectShape borderColor equals: Color transparent
]

{ #category : 'tests' }
OPBPMNValidationUITest >> testValidateModelCommandOpensResultsGUIAndAppliesLosslessTransientHighlights [

	| activity dataObject editorDouble command activation validationGui activityShape dataObjectShape theme |
	activity := OPBPMNActivityModel new name: 'Unconnected Task'.
	dataObject := OPBPMNDataObjectModel new name: 'Loose Data'.
	model
		add: activity;
		add: dataObject.
	diagramController showAllElements.
	theme := diagramController diagramElement diagramTheme.

	activation := OPBPMNValidateModelCommand modelMenuActivation.
	self assert: activation class identicalTo: OPModelMenuActivation.

	editorDouble := Mock new.
	editorDouble stub diagramController willReturn: diagramController.
	command := OPBPMNValidateModelCommand new.
	self assert: command defaultMenuItemName equals: 'Validate model'.
	self assert: command validator class identicalTo: OPBPMNModelValidator.
	command prepareFullExecutionInContext: editorDouble.
	validationGui := command execute.

	self assert: validationGui class identicalTo: OPValidationResultsGUI.
	self assert: validationGui isOpen description: 'Validate command must open a managed OPValidationResultsGUI window'.
	self assert: (OPValidationRegistry default guiFor: diagramController ifAbsent: [ nil ]) identicalTo: validationGui.
	self
		assert: validationGui documentationLink isVisible
		description: 'BPMN validation results window must show the general documentation link'.
	self assert: validationGui resultsTable columns size equals: 4.

	activityShape := (diagramController controllerForModel: activity) diagramElement.
	dataObjectShape := (diagramController controllerForModel: dataObject) diagramElement.
	self assert: activityShape roassalShape borderColor equals: theme errorColor.
	self assert: dataObjectShape roassalShape borderColor equals: theme warningColor.
	self assert: activityShape borderColor equals: Color black.
	self assert: dataObjectShape borderColor equals: Color transparent
]

{ #category : 'tests' }
OPBPMNValidationUITest >> testValidationCommandsAreExecutableOnlyInBPMNEditor [

	| bpmnContext otherNotationContext |
	bpmnContext := CmdSimpleToolContext for: (OPEditor on: OPBPMNPlugin new).
	otherNotationContext := CmdSimpleToolContext for: (OPEditor on: OPTestPlugin new).
	{
		OPBPMNValidateModelCommand.
		OPBPMNRemoveValidationHighlightsCommand } do: [ :eachCommandClass |
			self
				assert: (eachCommandClass canBeExecutedInContext: bpmnContext)
				description: [ '{1} must be offered in the Model menu of a BPMN editor' format: { eachCommandClass name } ].
			self
				deny: (eachCommandClass canBeExecutedInContext: otherNotationContext)
				description: [ '{1} must not be offered in the Model menu of other notations' format: { eachCommandClass name } ] ]
]

{ #category : 'tests' }
OPBPMNValidationUITest >> testValidationMenuGroupProperties [

	| menuGroup |
	menuGroup := OPBPMNValidationMenuGroup new.
	self assert: menuGroup name equals: 'Validations'.
	self assert: menuGroup order equals: 20.
	self deny: menuGroup icon identicalTo: nil
]

{ #category : 'tests' }
OPBPMNValidationUITest >> testValidationReactsToDeleteUndoHideShowLayoutAndRootDiagnostics [

	| startEvent activity editorDouble command gui undoManager scheduledAction activityMessage rootMessage startShape theme initialBounds movedBounds activityElement |
	startEvent := OPBPMNStartEventModel new name: 'Loose Start'.
	activity := OPBPMNActivityModel new name: 'Loose Task'.
	model
		add: startEvent;
		add: activity.
	diagramController showAllElements.
	theme := diagramController diagramElement diagramTheme.

	editorDouble := Mock new.
	editorDouble stub diagramController willReturn: diagramController.
	command := OPBPMNValidateModelCommand new.
	command prepareFullExecutionInContext: editorDouble.
	gui := command execute.

	scheduledAction := nil.
	gui session autoRefreshScheduler: [ :delayMilliseconds :actionBlock |
			scheduledAction := actionBlock.
			nil ].

	rootMessage := gui resultsTable items detect: [ :eachMessage | eachMessage objectReference == model ].
	activityMessage := gui resultsTable items detect: [ :eachMessage | eachMessage objectReference == activity ].
	self assert: (gui objectDisplayNameFor: rootMessage) equals: model asString.
	self assert: (gui objectDisplayNameFor: activityMessage) equals: activity asString.

	undoManager := diagramController undoManager.

	"Hide and show activity updates (off-diagram) without marking stale or mislabeling root model"
	undoManager
		inTransactionLabeled: 'Hide activity'
		do: [ undoManager execute: (OPHideDiagramElementCommand model: activity diagramController: diagramController) ].
	self assert: (gui objectDisplayNameFor: activityMessage) equals: activity asString , ' (off-diagram)'.
	self assert: (gui objectDisplayNameFor: rootMessage) equals: model asString.
	self deny: gui session isStale description: 'Hiding an element must not mark BPMN validation stale'.

	undoManager undo.
	self assert: (gui objectDisplayNameFor: activityMessage) equals: activity asString.

	"Hidden-before-run startEvent receives highlight automatically when later shown"
	undoManager
		inTransactionLabeled: 'Hide start before rerun'
		do: [ undoManager execute: (OPHideDiagramElementCommand model: startEvent diagramController: diagramController) ].
	gui rerunButton click.
	undoManager undo.
	startShape := (diagramController controllerForModel: startEvent) roassalShape.
	self assert: startShape borderColor equals: theme errorColor.

	"Layout move does not mark stale or schedule refresh"
	scheduledAction := nil.
	activityElement := (diagramController controllerForModel: activity) diagramElement.
	initialBounds := activityElement bounds.
	movedBounds := OPNodeBounds withPosition: initialBounds position + (50 @ 20) extent: initialBounds extent.
	undoManager
		inTransactionLabeled: 'Move activity'
		do: [ undoManager execute: (OPChangeBoundsCommand element: activityElement oldBounds: initialBounds newBounds: movedBounds) ].
	self deny: gui session isStale description: 'Layout bounds change must not mark BPMN validation stale'.
	self assert: scheduledAction isNil description: 'Layout bounds change must not schedule auto-refresh'.

	"Deleting startEvent prunes its ghost rows immediately while keeping root model diagnostic; Undo + auto-refresh restores both"
	undoManager
		inTransactionLabeled: 'Delete start'
		do: [ undoManager execute: (OPRemoveModelElementCommand model: startEvent projectController: projectController) ].
	self
		deny: (gui resultsTable items anySatisfy: [ :eachMessage | eachMessage objectReference == startEvent ])
		description: 'Deleted BPMN StartEvent must be pruned immediately from validation table'.
	self
		assert: (gui resultsTable items anySatisfy: [ :eachMessage | eachMessage objectReference == model ])
		description: 'Root OPBPMNModel diagnostic must not be pruned when a child node is deleted'.

	self deny: scheduledAction identicalTo: nil.
	scheduledAction value.
	self deny: gui session isStale description: 'Scheduled auto-refresh must complete cleanly'.

	scheduledAction := nil.
	undoManager undo.
	self deny: scheduledAction identicalTo: nil.
	scheduledAction value.
	self
		assert: (gui resultsTable items anySatisfy: [ :eachMessage | eachMessage objectReference == startEvent ])
		description: 'Undoing deletion must restore StartEvent diagnostics via auto-refresh'.
	startShape := (diagramController controllerForModel: startEvent) roassalShape.
	self assert: startShape borderColor equals: theme errorColor
]

{ #category : 'tests' }
OPBPMNValidationUITest >> testValidationSessionComposesUnderSimulationHighlightAndRestoresCleanly [

	| startEvent startShape validationSession simulationHighlighter theme |
	startEvent := OPBPMNStartEventModel new name: 'Loose Start'.
	model add: startEvent.
	diagramController showAllElements.
	theme := diagramController diagramElement diagramTheme.
	startShape := (diagramController controllerForModel: startEvent) roassalShape.

	validationSession := OPValidationSession diagramController: diagramController validator: OPBPMNModelValidator new.
	[
		validationSession
			start;
			run.
		self assert: startShape borderColor equals: theme errorColor.

		simulationHighlighter := OPDiagramHighlighter
			                         on: diagramController
			                         layer: #simulationState
			                         priority: OPDiagramHighlighter simulationStatePriority.
		simulationHighlighter highlightStrokeOfModel: startEvent color: theme successColor width: 3.
		self assert: startShape borderColor equals: theme successColor.
		self assert: startShape border width equals: 3.

		validationSession clearHighlights.
		self assert: startShape borderColor equals: theme successColor.
		self assert: startShape border width equals: 3.

		simulationHighlighter clearAll.
		self assert: startShape borderColor equals: theme inkColor.
		self assert: startShape border width equals: 1 ] ensure: [ validationSession close ]
]
