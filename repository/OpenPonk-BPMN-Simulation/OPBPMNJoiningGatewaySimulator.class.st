"
Abstract BPMN gateway simulator tracking incoming token counts per incoming flow for joining gateways (parallel and inclusive). Subclasses define the concrete token-merge firing rule in #addBpmnTokens:from:.
"
Class {
	#name : 'OPBPMNJoiningGatewaySimulator',
	#superclass : 'OPBPMNGatewaySimulator',
	#instVars : [
		'incomingBpmnTokens'
	],
	#category : 'OpenPonk-BPMN-Simulation-Simulation',
	#package : 'OpenPonk-BPMN-Simulation',
	#tag : 'Simulation'
}

{ #category : 'accessing' }
OPBPMNJoiningGatewaySimulator >> incomingBpmnTokens [

	^ incomingBpmnTokens
]

{ #category : 'accessing' }
OPBPMNJoiningGatewaySimulator >> incomingBpmnTokens: aDictionary [

	incomingBpmnTokens := aDictionary
]

{ #category : 'initialization' }
OPBPMNJoiningGatewaySimulator >> initialize [

	super initialize.
	incomingBpmnTokens := Dictionary new
]

{ #category : 'creation' }
OPBPMNJoiningGatewaySimulator >> loadConnectedItems [

	super loadConnectedItems.
	model incoming
		select: [ :flow | diagramSimulator class hasSimulatorFor: flow ]
		thenDo: [ :flow | self incomingBpmnTokens at: (diagramSimulator simulatorOf: flow) put: 0 ]
]

{ #category : 'actions' }
OPBPMNJoiningGatewaySimulator >> loadState [

	super loadState.
	incomingBpmnTokens keysDo: [ :eachFlow | incomingBpmnTokens at: eachFlow put: 0 ]
]
