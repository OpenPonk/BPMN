"
Unit tests for OPBPMNDataFlowSimulator.
Verifies token transfer and data association logic during simulation.
"
Class {
	#name : 'OPBPMNDataFlowSimulatorTest',
	#superclass : 'OPBPMNFlowSimulatorTest',
	#category : 'OpenPonk-BPMN-Simulation-Tests-Simulation',
	#package : 'OpenPonk-BPMN-Simulation-Tests',
	#tag : 'Simulation'
}

{ #category : 'running' }
OPBPMNDataFlowSimulatorTest >> exampleModel [

	^ OPBPMNDataFlowModel new
]

{ #category : 'running' }
OPBPMNDataFlowSimulatorTest >> simulatorClass [

	^ OPBPMNDataFlowSimulator
]

{ #category : 'tests' }
OPBPMNDataFlowSimulatorTest >> testFire [

	simulator fire.
	self assert: simulator bpmnTokens equals: 10.
	self assert: nodeOut bpmnTokens equals: 10
]

{ #category : 'tests' }
OPBPMNDataFlowSimulatorTest >> testIsSteppableDependsOnSourceAndOwnTokens [

	| disconnectedSimulator |
	self assert: simulator isSteppable description: 'Data flow must be steppable while source holds tokens'.
	nodeIn bpmnTokens: 0.
	self deny: simulator isSteppable description: 'Data flow must not be steppable when neither source nor flow holds tokens'.
	simulator bpmnTokens: 2.
	self assert: simulator isSteppable description: 'Data flow must remain steppable while holding its own tokens to clear them'.
	disconnectedSimulator := self simulatorClass model: self exampleModel.
	self deny: disconnectedSimulator isSteppable description: 'Data flow with nil source and zero tokens must not be steppable'
]

{ #category : 'tests' }
OPBPMNDataFlowSimulatorTest >> testTokens [

	self assert: simulator bpmnTokens equals: 0.
	simulator addBpmnTokens: 6.
	self assert: simulator bpmnTokens equals: 0.
	simulator addBpmnTokens: 3.
	self assert: simulator bpmnTokens equals: 0.
	simulator bpmnTokens: 0.
	self assert: simulator bpmnTokens equals: 0
]
