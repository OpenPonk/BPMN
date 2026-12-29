"
Unit tests for BPMN boundary event simulation, verifying event type mapping, interrupting and non-interrupting triggers, and resilience against unrelated model elements.
"
Class {
	#name : 'OPBPMNBoundaryEventSimulatorTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-BPMN-Simulation-Tests-Simulation',
	#package : 'OpenPonk-BPMN-Simulation-Tests',
	#tag : 'Simulation'
}

{ #category : 'tests' }
OPBPMNBoundaryEventSimulatorTest >> testCompensationBoundaryEventCatchesSiblingInSameScopeNotOtherPool [

	| model poolOne poolTwo taskOne taskTwo compensationOne compensationTwo throwCompensation diagramSimulator |
	model := OPBPMNModel new name: 'Compensation Scoping'.
	poolOne := OPBPMNPoolModel new name: 'Pool 1'.
	poolTwo := OPBPMNPoolModel new name: 'Pool 2'.
	taskOne := OPBPMNActivityModel new name: 'Book Hotel'.
	compensationOne := OPBPMNBoundaryEventModel new
		                   name: 'Compensate Hotel';
		                   type: OPBPMNNodeType CatchCompensation;
		                   isNonInterrupting: false;
		                   yourself.
	taskOne add: compensationOne.
	throwCompensation := OPBPMNIntermediateEventModel new
		                     name: 'Throw Compensation';
		                     type: OPBPMNNodeType CompensationThrow;
		                     yourself.
	poolOne
		add: taskOne;
		add: throwCompensation.
	taskTwo := OPBPMNActivityModel new name: 'Unrelated Task'.
	compensationTwo := OPBPMNBoundaryEventModel new
		                   name: 'Unrelated Compensation';
		                   type: OPBPMNNodeType CatchCompensation;
		                   isNonInterrupting: false;
		                   yourself.
	taskTwo add: compensationTwo.
	poolTwo add: taskTwo.
	model
		add: poolOne;
		add: poolTwo.

	diagramSimulator := OPBPMNSimulator model: model.
	diagramSimulator setDefaultStepping.
	(diagramSimulator simulatorOf: throwCompensation) bpmnTokens: 1.
	diagramSimulator step.

	self assert: (diagramSimulator simulatorOf: compensationOne) bpmnTokens equals: 1.
	self assert: (diagramSimulator simulatorOf: compensationTwo) bpmnTokens equals: 0
]

{ #category : 'tests' }
OPBPMNBoundaryEventSimulatorTest >> testErrorBoundaryEventDoesNotCatchErrorFromUnrelatedSubProcess [

	| model firstSubProcess secondSubProcess innerStart innerTask errorEnd flow1 flow2 firstBoundary secondBoundary firstHandler secondHandler normalEnd flowFirstBoundary flowSecondBoundary flowNormalEnd diagramSimulator |
	model := OPBPMNModel new name: 'Two SubProcesses'.
	firstSubProcess := OPBPMNSubProcessModel new name: 'FirstSP'.
	firstBoundary := OPBPMNBoundaryEventModel new
		                 name: 'FirstBE';
		                 type: OPBPMNNodeType Error;
		                 isNonInterrupting: false;
		                 yourself.
	firstHandler := OPBPMNActivityModel new name: 'FirstHandler'.
	flowFirstBoundary := OPBPMNFlowModel from: firstBoundary to: firstHandler.
	firstBoundary addFlow: flowFirstBoundary.
	firstHandler addFlow: flowFirstBoundary.
	firstSubProcess add: firstBoundary.

	secondSubProcess := OPBPMNSubProcessModel new name: 'SecondSP'.
	innerStart := OPBPMNStartEventModel new name: 'InnerStart'.
	innerTask := OPBPMNActivityModel new name: 'InnerTask'.
	errorEnd := OPBPMNEndEventModel new
		            name: 'InnerError';
		            type: OPBPMNNodeType Error;
		            yourself.
	flow1 := OPBPMNFlowModel from: innerStart to: innerTask.
	flow2 := OPBPMNFlowModel from: innerTask to: errorEnd.
	innerStart addFlow: flow1.
	innerTask
		addFlow: flow1;
		addFlow: flow2.
	errorEnd addFlow: flow2.
	secondSubProcess
		add: innerStart;
		add: innerTask;
		add: errorEnd;
		add: flow1;
		add: flow2.
	secondBoundary := OPBPMNBoundaryEventModel new
		                  name: 'SecondBE';
		                  type: OPBPMNNodeType Error;
		                  isNonInterrupting: false;
		                  yourself.
	secondHandler := OPBPMNActivityModel new name: 'SecondHandler'.
	flowSecondBoundary := OPBPMNFlowModel from: secondBoundary to: secondHandler.
	secondBoundary addFlow: flowSecondBoundary.
	secondHandler addFlow: flowSecondBoundary.
	secondSubProcess add: secondBoundary.

	normalEnd := OPBPMNEndEventModel new name: 'NormalEnd'.
	flowNormalEnd := OPBPMNFlowModel from: secondSubProcess to: normalEnd.
	secondSubProcess addFlow: flowNormalEnd.
	normalEnd addFlow: flowNormalEnd.
	model
		add: firstSubProcess;
		add: secondSubProcess;
		add: firstHandler;
		add: secondHandler;
		add: normalEnd;
		add: flowFirstBoundary;
		add: flowSecondBoundary;
		add: flowNormalEnd.

	diagramSimulator := OPBPMNSimulator model: model.
	diagramSimulator setDefaultStepping.
	(diagramSimulator simulatorOf: secondSubProcess) addBpmnTokens: 1 from: nil.

	6 timesRepeat: [ diagramSimulator isSteppable ifTrue: [ diagramSimulator step ] ].

	self assert: (diagramSimulator simulatorOf: firstBoundary) bpmnTokens equals: 0.
	self assert: (diagramSimulator simulatorOf: firstHandler) bpmnTokens equals: 0.
	self assert: (diagramSimulator simulatorOf: secondHandler) bpmnTokens equals: 1.
	self assert: (diagramSimulator simulatorOf: secondSubProcess) bpmnTokens equals: 0.
	self assert: (diagramSimulator simulatorOf: normalEnd) bpmnTokens equals: 0
]

{ #category : 'tests' }
OPBPMNBoundaryEventSimulatorTest >> testInterruptingBoundaryEventCapturesTokensAndClearsSource [

	| model subProcess boundaryEvent throwEvent nextTask flow diagramSimulator boundarySimulator throwSimulator nextSimulator |
	model := OPBPMNModel new name: 'Interrupting Boundary Model'.
	subProcess := OPBPMNSubProcessModel new name: 'SubProcess'.
	boundaryEvent := OPBPMNBoundaryEventModel new
		                 name: 'CatchEscalation';
		                 type: OPBPMNNodeType Escalation;
		                 isNonInterrupting: false;
		                 yourself.
	throwEvent := OPBPMNIntermediateEventModel new
		              name: 'ThrowEscalation';
		              type: OPBPMNNodeType EscalationThrow;
		              yourself.
	nextTask := OPBPMNActivityModel new name: 'AfterThrow'.
	flow := OPBPMNFlowModel from: throwEvent to: nextTask.
	throwEvent addFlow: flow.
	nextTask addFlow: flow.
	subProcess
		add: throwEvent;
		add: nextTask;
		add: flow;
		add: boundaryEvent.
	model add: subProcess.

	diagramSimulator := OPBPMNSimulator model: model.
	diagramSimulator setDefaultStepping.
	boundarySimulator := diagramSimulator simulatorOf: boundaryEvent.
	throwSimulator := diagramSimulator simulatorOf: throwEvent.
	nextSimulator := diagramSimulator simulatorOf: nextTask.

	throwSimulator bpmnTokens: 2.
	diagramSimulator step.
	self assert: boundarySimulator bpmnTokens equals: 2.
	self assert: throwSimulator bpmnTokens equals: 0.
	self assert: nextSimulator bpmnTokens equals: 0
]

{ #category : 'tests' }
OPBPMNBoundaryEventSimulatorTest >> testInterruptingBoundaryEventClearsParallelTokensInsideHostSubProcess [

	| model subProcess innerStart parallelFork branchTaskA branchTaskB errorEnd flowStart flowError flowBranchA flowBranchB boundaryEvent errorHandler flowBoundary diagramSimulator |
	model := OPBPMNModel new name: 'Parallel SubProcess Interruption'.
	subProcess := OPBPMNSubProcessModel new name: 'SP'.
	innerStart := OPBPMNStartEventModel new name: 'Start'.
	parallelFork := OPBPMNGatewayModel new
		                name: 'Fork';
		                type: OPBPMNNodeType Parallel;
		                yourself.
	branchTaskA := OPBPMNActivityModel new name: 'BranchA'.
	branchTaskB := OPBPMNActivityModel new name: 'BranchB'.
	errorEnd := OPBPMNEndEventModel new
		            name: 'ErrorEnd';
		            type: OPBPMNNodeType Error;
		            yourself.
	flowStart := OPBPMNFlowModel from: innerStart to: parallelFork.
	flowError := OPBPMNFlowModel from: parallelFork to: errorEnd.
	flowBranchA := OPBPMNFlowModel from: parallelFork to: branchTaskA.
	flowBranchB := OPBPMNFlowModel from: branchTaskA to: branchTaskB.
	innerStart addFlow: flowStart.
	parallelFork
		addFlow: flowStart;
		addFlow: flowError;
		addFlow: flowBranchA.
	errorEnd addFlow: flowError.
	branchTaskA
		addFlow: flowBranchA;
		addFlow: flowBranchB.
	branchTaskB addFlow: flowBranchB.
	subProcess
		add: innerStart;
		add: parallelFork;
		add: branchTaskA;
		add: branchTaskB;
		add: errorEnd;
		add: flowStart;
		add: flowError;
		add: flowBranchA;
		add: flowBranchB.
	boundaryEvent := OPBPMNBoundaryEventModel new
		                 name: 'CatchError';
		                 type: OPBPMNNodeType Error;
		                 isNonInterrupting: false;
		                 yourself.
	errorHandler := OPBPMNActivityModel new name: 'HandleError'.
	flowBoundary := OPBPMNFlowModel from: boundaryEvent to: errorHandler.
	boundaryEvent addFlow: flowBoundary.
	errorHandler addFlow: flowBoundary.
	subProcess add: boundaryEvent.
	model
		add: subProcess;
		add: errorHandler;
		add: flowBoundary.

	diagramSimulator := OPBPMNSimulator model: model.
	diagramSimulator setDefaultStepping.
	(diagramSimulator simulatorOf: subProcess) addBpmnTokens: 1 from: nil.

	3 timesRepeat: [ diagramSimulator step ].

	self assert: (diagramSimulator simulatorOf: boundaryEvent) bpmnTokens equals: 1.
	self assert: (diagramSimulator simulatorOf: branchTaskA) bpmnTokens equals: 0.
	self assert: (diagramSimulator simulatorOf: branchTaskB) bpmnTokens equals: 0
]

{ #category : 'tests' }
OPBPMNBoundaryEventSimulatorTest >> testLoadConnectedItemsIgnoresElementsWithoutType [

	| model activity boundaryEvent annotation association simulator |
	model := OPBPMNModel new name: 'Boundary Model'.
	activity := OPBPMNActivityModel new name: 'Task'.
	boundaryEvent := OPBPMNBoundaryEventModel new
		                 name: 'Escalation';
		                 type: OPBPMNNodeType Escalation;
		                 yourself.
	annotation := OPBPMNAnnotationModel new name: 'Note'.
	association := OPBPMNAssociationModel new
		               source: activity;
		               target: annotation;
		               yourself.
	activity
		add: boundaryEvent;
		addAssociation: association.
	model
		add: activity;
		add: annotation;
		add: association.

	simulator := OPBPMNSimulator model: model.
	self assert: (simulator simulatorOf: boundaryEvent) class identicalTo: OPBPMNBoundaryEventSimulator
]

{ #category : 'tests' }
OPBPMNBoundaryEventSimulatorTest >> testLoadConnectedItemsIgnoresUnmappedEventType [

	| model activity boundaryEvent diagramSimulator |
	model := OPBPMNModel new name: 'Timer Boundary Model'.
	activity := OPBPMNActivityModel new name: 'Task'.
	boundaryEvent := OPBPMNBoundaryEventModel new
		                 name: 'Timer';
		                 type: OPBPMNNodeType Timer;
		                 yourself.
	activity add: boundaryEvent.
	model add: activity.

	diagramSimulator := OPBPMNSimulator model: model.
	self assert: (diagramSimulator simulatorOf: boundaryEvent) bpmnTokens equals: 0
]

{ #category : 'tests' }
OPBPMNBoundaryEventSimulatorTest >> testNonInterruptingBoundaryEventCapturesTokensAndPreservesSource [

	| model activity boundaryEvent throwEvent nextTask flow diagramSimulator boundarySimulator throwSimulator nextSimulator |
	model := OPBPMNModel new name: 'NonInterrupting Boundary Model'.
	activity := OPBPMNActivityModel new name: 'Task'.
	boundaryEvent := OPBPMNBoundaryEventModel new
		                 name: 'CatchSignal';
		                 type: OPBPMNNodeType Signal;
		                 isNonInterrupting: true;
		                 yourself.
	throwEvent := OPBPMNIntermediateEventModel new
		              name: 'ThrowSignal';
		              type: OPBPMNNodeType SignalThrow;
		              yourself.
	nextTask := OPBPMNActivityModel new name: 'AfterSignal'.
	flow := OPBPMNFlowModel from: throwEvent to: nextTask.
	throwEvent addFlow: flow.
	nextTask addFlow: flow.
	activity add: boundaryEvent.
	model
		add: activity;
		add: throwEvent;
		add: nextTask;
		add: flow.

	diagramSimulator := OPBPMNSimulator model: model.
	diagramSimulator setDefaultStepping.
	boundarySimulator := diagramSimulator simulatorOf: boundaryEvent.
	throwSimulator := diagramSimulator simulatorOf: throwEvent.
	nextSimulator := diagramSimulator simulatorOf: nextTask.

	throwSimulator bpmnTokens: 2.
	diagramSimulator step.
	self assert: boundarySimulator bpmnTokens equals: 2.
	self assert: nextSimulator bpmnTokens equals: 2
]

{ #category : 'tests' }
OPBPMNBoundaryEventSimulatorTest >> testNonInterruptingEscalationAllowsBothBoundaryAndSubProcessCompletion [

	| model subProcess innerStart escalationEnd innerFlow boundaryEvent escalationHandler normalHandler flowBoundary flowNormal diagramSimulator |
	model := OPBPMNModel new name: 'Non-Interrupting Escalation'.
	subProcess := OPBPMNSubProcessModel new name: 'SP'.
	innerStart := OPBPMNStartEventModel new name: 'InnerStart'.
	escalationEnd := OPBPMNEndEventModel new
		                 name: 'EscalateEnd';
		                 type: OPBPMNNodeType EscalationThrow;
		                 yourself.
	innerFlow := OPBPMNFlowModel from: innerStart to: escalationEnd.
	innerStart addFlow: innerFlow.
	escalationEnd addFlow: innerFlow.
	subProcess
		add: innerStart;
		add: escalationEnd;
		add: innerFlow.
	boundaryEvent := OPBPMNBoundaryEventModel new
		                 name: 'NonIntEscalation';
		                 type: OPBPMNNodeType Escalation;
		                 isNonInterrupting: true;
		                 yourself.
	escalationHandler := OPBPMNActivityModel new name: 'NotifyManager'.
	normalHandler := OPBPMNActivityModel new name: 'ContinueProcess'.
	flowBoundary := OPBPMNFlowModel from: boundaryEvent to: escalationHandler.
	flowNormal := OPBPMNFlowModel from: subProcess to: normalHandler.
	boundaryEvent addFlow: flowBoundary.
	escalationHandler addFlow: flowBoundary.
	subProcess
		add: boundaryEvent;
		addFlow: flowNormal.
	normalHandler addFlow: flowNormal.
	model
		add: subProcess;
		add: escalationHandler;
		add: normalHandler;
		add: flowBoundary;
		add: flowNormal.

	diagramSimulator := OPBPMNSimulator model: model.
	diagramSimulator setDefaultStepping.
	(diagramSimulator simulatorOf: subProcess) addBpmnTokens: 1 from: nil.

	5 timesRepeat: [ diagramSimulator isSteppable ifTrue: [ diagramSimulator step ] ].

	self assert: (diagramSimulator simulatorOf: escalationHandler) bpmnTokens equals: 1.
	self assert: (diagramSimulator simulatorOf: normalHandler) bpmnTokens equals: 1
]
