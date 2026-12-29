"
Simulator component for BPMN end events.
Handles token consumption and finalizes process paths upon execution.
"
Class {
	#name : 'OPBPMNEndEventSimulator',
	#superclass : 'OPBPMNEventSimulator',
	#category : 'OpenPonk-BPMN-Simulation-Simulation',
	#package : 'OpenPonk-BPMN-Simulation',
	#tag : 'Simulation'
}

{ #category : 'actions' }
OPBPMNEndEventSimulator >> fire [

	self model type = OPBPMNNodeType Terminate ifTrue: [
			diagramSimulator elementsDo: [ :eachElement | eachElement bpmnTokens: 0 ].
			^ self ].
	self outgoingDo: [ :eachFlow |
		(eachFlow isKindOf: OPBPMNMessageFlowSimulator) ifTrue: [ eachFlow addBpmnTokens: self bpmnTokens ] ].
	self bpmnTokens: 0
]
