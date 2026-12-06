"
Simulator component for BPMN parallel (AND) gateways.
Synchronizes all incoming sequence flows, waiting for tokens on each, before splitting the token concurrently to all outgoing sequence flows.
"
Class {
	#name : 'OPBPMNParallelGatewaySimulator',
	#superclass : 'OPBPMNJoiningGatewaySimulator',
	#category : 'OpenPonk-BPMN-Simulation-Simulation',
	#package : 'OpenPonk-BPMN-Simulation',
	#tag : 'Simulation'
}

{ #category : 'adding' }
OPBPMNParallelGatewaySimulator >> addBpmnTokens: anInteger from: aFlow [

	| tokenAmount |
	self incomingBpmnTokens at: aFlow update: [ :value | value + anInteger ].

	(self incomingBpmnTokens values allSatisfy: [ :each | each strictlyPositive ]) ifFalse: [ ^ self ].

	tokenAmount := self incomingBpmnTokens values min.
	self bpmnTokens: self bpmnTokens + tokenAmount.
	self incomingBpmnTokens keysDo: [ :key | self incomingBpmnTokens at: key update: [ :value | value - tokenAmount ] ]
]

{ #category : 'testing' }
OPBPMNParallelGatewaySimulator >> isConfigurable [

	^ false
]
