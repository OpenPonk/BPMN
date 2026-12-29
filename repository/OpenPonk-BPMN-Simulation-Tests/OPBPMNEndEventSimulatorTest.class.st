"
Unit tests for OPBPMNEndEventSimulator.
Verifies token consumption and process termination behavior at end events.
"
Class {
	#name : 'OPBPMNEndEventSimulatorTest',
	#superclass : 'OPBPMNNodeSimulatorTest',
	#category : 'OpenPonk-BPMN-Simulation-Tests-Simulation',
	#package : 'OpenPonk-BPMN-Simulation-Tests',
	#tag : 'Simulation'
}

{ #category : 'accessing' }
OPBPMNEndEventSimulatorTest >> exampleModel [

	^ OPBPMNEndEventModel new
]

{ #category : 'accessing' }
OPBPMNEndEventSimulatorTest >> simulatorClass [

	^ OPBPMNEndEventSimulator
]

{ #category : 'tests' }
OPBPMNEndEventSimulatorTest >> testFire [

	model type: OPBPMNNodeType None.
	simulator addBpmnTokens: 3 from: flowIn1.
	self assert: simulator bpmnTokens equals: 3.
	self assert: flowOut1 bpmnTokens equals: 0.
	simulator fire.
	self assert: simulator bpmnTokens equals: 0.
	self assert: flowOut1 bpmnTokens equals: 0
]

{ #category : 'tests' }
OPBPMNEndEventSimulatorTest >> testFireForwardsTokensToOutgoingMessageFlowOnly [

	| messageFlowOut |
	model type: OPBPMNNodeType Send.
	messageFlowOut := OPBPMNMessageFlowSimulator model: OPBPMNMessageFlowModel new.
	simulator addedOutgoing: messageFlowOut.
	simulator addBpmnTokens: 2 from: flowIn1.

	simulator fire.

	self assert: simulator bpmnTokens equals: 0.
	self assert: messageFlowOut bpmnTokens equals: 2.
	self assert: flowOut1 bpmnTokens equals: 0
]

{ #category : 'tests' }
OPBPMNEndEventSimulatorTest >> testFireTerminateClearsAllDiagramSimulatorTokens [

	| testModel start task end flow1 flow2 diagramSimulator |
	testModel := OPBPMNModel new name: 'Terminate Model'.
	start := OPBPMNStartEventModel new name: 'Start'.
	task := OPBPMNActivityModel new name: 'Task'.
	end := OPBPMNEndEventModel new
		       name: 'TerminateEnd';
		       type: OPBPMNNodeType Terminate;
		       yourself.
	flow1 := OPBPMNFlowModel from: start to: task.
	flow2 := OPBPMNFlowModel from: task to: end.
	start addFlow: flow1.
	task
		addFlow: flow1;
		addFlow: flow2.
	end addFlow: flow2.
	testModel
		add: start;
		add: task;
		add: end;
		add: flow1;
		add: flow2.

	diagramSimulator := OPBPMNSimulator model: testModel.
	(diagramSimulator simulatorOf: task) bpmnTokens: 5.
	(diagramSimulator simulatorOf: end) bpmnTokens: 1.

	(diagramSimulator simulatorOf: end) fire.
	diagramSimulator elementsDo: [ :each | self assert: each bpmnTokens equals: 0 ]
]

{ #category : 'tests' }
OPBPMNEndEventSimulatorTest >> testMessageSendEndEventUnblocksCrossPoolReceiveEvent [

	| testModel senderPool receiverPool startEvent sendEndEvent receiveEvent afterReceiveTask flowToEnd flowAfterReceive messageFlow diagramSimulator |
	testModel := OPBPMNModel new name: 'Message Send End Event Collaboration'.
	senderPool := OPBPMNPoolModel new name: 'Sender Pool'.
	receiverPool := OPBPMNPoolModel new name: 'Receiver Pool'.
	startEvent := OPBPMNStartEventModel new name: 'Start'.
	sendEndEvent := OPBPMNEndEventModel new
		                name: 'Send Result';
		                type: OPBPMNNodeType Send;
		                yourself.
	flowToEnd := OPBPMNFlowModel from: startEvent to: sendEndEvent.
	startEvent addFlow: flowToEnd.
	sendEndEvent addFlow: flowToEnd.
	senderPool
		add: startEvent;
		add: sendEndEvent;
		add: flowToEnd.

	receiveEvent := OPBPMNIntermediateEventModel new
		                name: 'Await Result';
		                type: OPBPMNNodeType Receive;
		                yourself.
	afterReceiveTask := OPBPMNActivityModel new name: 'Process Result'.
	flowAfterReceive := OPBPMNFlowModel from: receiveEvent to: afterReceiveTask.
	receiveEvent addFlow: flowAfterReceive.
	afterReceiveTask addFlow: flowAfterReceive.
	receiverPool
		add: receiveEvent;
		add: afterReceiveTask;
		add: flowAfterReceive.

	messageFlow := OPBPMNMessageFlowModel from: sendEndEvent to: receiveEvent.
	sendEndEvent addFlow: messageFlow.
	receiveEvent addFlow: messageFlow.
	testModel
		add: senderPool;
		add: receiverPool;
		add: messageFlow.

	diagramSimulator := OPBPMNSimulator model: testModel.
	diagramSimulator setDefaultStepping.
	(diagramSimulator simulatorOf: receiveEvent) bpmnTokens: 1.

	10 timesRepeat: [ diagramSimulator isSteppable ifTrue: [ diagramSimulator step ] ].

	self
		deny: (diagramSimulator simulatorOf: receiveEvent) blocked
		description: 'Receive event must be unblocked by message end event'.
	self assert: (diagramSimulator simulatorOf: afterReceiveTask) bpmnTokens equals: 1
]
