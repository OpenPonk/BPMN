"
Unit tests for expanded BPMN subprocess simulation, verifying inner start and end event wiring, token forwarding, and tolerance for attached associations.
"
Class {
	#name : 'OPBPMNSubProcessSimulatorTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-BPMN-Simulation-Tests-Simulation',
	#package : 'OpenPonk-BPMN-Simulation-Tests',
	#tag : 'Simulation'
}

{ #category : 'tests' }
OPBPMNSubProcessSimulatorTest >> testAddBpmnTokensForwardsToInnerStartEventsAndEndEventPropagatesBack [

	| testModel subProcess innerStart innerEnd innerFlow diagramSimulator subProcessSimulator innerStartSimulator |
	testModel := OPBPMNModel new name: 'SubProcess Flow'.
	subProcess := OPBPMNSubProcessModel new name: 'SP'.
	innerStart := OPBPMNStartEventModel new name: 'InnerStart'.
	innerEnd := OPBPMNEndEventModel new name: 'InnerEnd'.
	innerFlow := OPBPMNFlowModel from: innerStart to: innerEnd.
	innerStart addFlow: innerFlow.
	innerEnd addFlow: innerFlow.
	subProcess
		add: innerStart;
		add: innerEnd;
		add: innerFlow.
	testModel add: subProcess.

	diagramSimulator := OPBPMNSimulator model: testModel.
	diagramSimulator setDefaultStepping.
	subProcessSimulator := diagramSimulator simulatorOf: subProcess.
	innerStartSimulator := diagramSimulator simulatorOf: innerStart.

	self assert: subProcessSimulator startEvents size equals: 1.
	self assert: innerStartSimulator bpmnTokens equals: 0.

	subProcessSimulator addBpmnTokens: 3 from: nil.
	self assert: innerStartSimulator bpmnTokens equals: 3.

	diagramSimulator step.
	self assert: (diagramSimulator simulatorOf: innerEnd) bpmnTokens equals: 3.

	diagramSimulator step.
	self assert: subProcessSimulator bpmnTokens equals: 3.
	self assert: (diagramSimulator simulatorOf: innerEnd) bpmnTokens equals: 0
]

{ #category : 'tests' }
OPBPMNSubProcessSimulatorTest >> testEmptySubProcessLoadsWithNoStartEvents [

	| testModel subProcess diagramSimulator subProcessSimulator |
	testModel := OPBPMNModel new name: 'Empty SubProcess'.
	subProcess := OPBPMNSubProcessModel new name: 'EmptySP'.
	testModel add: subProcess.

	diagramSimulator := OPBPMNSimulator model: testModel.
	subProcessSimulator := diagramSimulator simulatorOf: subProcess.
	self assertEmpty: subProcessSimulator startEvents
]

{ #category : 'tests' }
OPBPMNSubProcessSimulatorTest >> testErrorEndEventDoesNotForwardTokenToNormalOutgoingFlow [

	| testModel subProcess innerStart errorEnd innerFlow boundaryEvent errorHandler normalHandler flowBoundary flowNormal diagramSimulator |
	testModel := OPBPMNModel new name: 'SubProcess Error Flow'.
	subProcess := OPBPMNSubProcessModel new name: 'SP'.
	innerStart := OPBPMNStartEventModel new name: 'InnerStart'.
	errorEnd := OPBPMNEndEventModel new
		            name: 'InnerError';
		            type: OPBPMNNodeType Error;
		            yourself.
	innerFlow := OPBPMNFlowModel from: innerStart to: errorEnd.
	innerStart addFlow: innerFlow.
	errorEnd addFlow: innerFlow.
	subProcess
		add: innerStart;
		add: errorEnd;
		add: innerFlow.
	boundaryEvent := OPBPMNBoundaryEventModel new
		                 name: 'CatchError';
		                 type: OPBPMNNodeType Error;
		                 isNonInterrupting: false;
		                 yourself.
	errorHandler := OPBPMNActivityModel new name: 'HandleError'.
	normalHandler := OPBPMNActivityModel new name: 'NormalNext'.
	flowBoundary := OPBPMNFlowModel from: boundaryEvent to: errorHandler.
	flowNormal := OPBPMNFlowModel from: subProcess to: normalHandler.
	boundaryEvent addFlow: flowBoundary.
	errorHandler addFlow: flowBoundary.
	subProcess
		add: boundaryEvent;
		addFlow: flowNormal.
	normalHandler addFlow: flowNormal.
	testModel
		add: subProcess;
		add: errorHandler;
		add: normalHandler;
		add: flowBoundary;
		add: flowNormal.

	diagramSimulator := OPBPMNSimulator model: testModel.
	diagramSimulator setDefaultStepping.
	(diagramSimulator simulatorOf: subProcess) addBpmnTokens: 1 from: nil.

	5 timesRepeat: [ diagramSimulator isSteppable ifTrue: [ diagramSimulator step ] ].

	self assert: (diagramSimulator simulatorOf: errorHandler) bpmnTokens equals: 1.
	self assert: (diagramSimulator simulatorOf: normalHandler) bpmnTokens equals: 0.
	self assert: (diagramSimulator simulatorOf: flowNormal) bpmnTokens equals: 0
]

{ #category : 'tests' }
OPBPMNSubProcessSimulatorTest >> testInterruptingEscalationEndEventDoesNotForwardTokenToNormalOutgoingFlow [

	| testModel subProcess innerStart escalationEnd innerFlow boundaryEvent escalationHandler normalHandler flowBoundary flowNormal diagramSimulator |
	testModel := OPBPMNModel new name: 'SubProcess Interrupting Escalation'.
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
		                 name: 'InterruptEscalation';
		                 type: OPBPMNNodeType Escalation;
		                 isNonInterrupting: false;
		                 yourself.
	escalationHandler := OPBPMNActivityModel new name: 'HandleEscalation'.
	normalHandler := OPBPMNActivityModel new name: 'NormalNext'.
	flowBoundary := OPBPMNFlowModel from: boundaryEvent to: escalationHandler.
	flowNormal := OPBPMNFlowModel from: subProcess to: normalHandler.
	boundaryEvent addFlow: flowBoundary.
	escalationHandler addFlow: flowBoundary.
	subProcess
		add: boundaryEvent;
		addFlow: flowNormal.
	normalHandler addFlow: flowNormal.
	testModel
		add: subProcess;
		add: escalationHandler;
		add: normalHandler;
		add: flowBoundary;
		add: flowNormal.

	diagramSimulator := OPBPMNSimulator model: testModel.
	diagramSimulator setDefaultStepping.
	(diagramSimulator simulatorOf: subProcess) addBpmnTokens: 1 from: nil.

	5 timesRepeat: [ diagramSimulator isSteppable ifTrue: [ diagramSimulator step ] ].

	self assert: (diagramSimulator simulatorOf: escalationHandler) bpmnTokens equals: 1.
	self assert: (diagramSimulator simulatorOf: normalHandler) bpmnTokens equals: 0.
	self assert: (diagramSimulator simulatorOf: flowNormal) bpmnTokens equals: 0
]

{ #category : 'tests' }
OPBPMNSubProcessSimulatorTest >> testLoadConnectedItemsIgnoresAttachedAssociation [

	| testModel subProcess innerStart innerEnd innerFlow annotation association diagramSimulator subProcessSimulator |
	testModel := OPBPMNModel new name: 'SubProcess With Association'.
	subProcess := OPBPMNSubProcessModel new name: 'SP'.
	innerStart := OPBPMNStartEventModel new name: 'InnerStart'.
	innerEnd := OPBPMNEndEventModel new name: 'InnerEnd'.
	innerFlow := OPBPMNFlowModel from: innerStart to: innerEnd.
	innerStart addFlow: innerFlow.
	innerEnd addFlow: innerFlow.
	subProcess
		add: innerStart;
		add: innerEnd;
		add: innerFlow.
	annotation := OPBPMNAnnotationModel new name: 'Note'.
	association := OPBPMNAssociationModel new
		               source: subProcess;
		               target: annotation;
		               yourself.
	subProcess addAssociation: association.
	testModel
		add: subProcess;
		add: annotation;
		add: association.

	diagramSimulator := OPBPMNSimulator model: testModel.
	subProcessSimulator := diagramSimulator simulatorOf: subProcess.
	self assert: subProcessSimulator startEvents size equals: 1.
	self assert: subProcessSimulator startEvents first model identicalTo: innerStart
]
