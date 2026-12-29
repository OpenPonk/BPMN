"
Simulator component for BPMN boundary events. Manages attachment to activities and triggers exceptional flow or interrupts based on event types.
"
Class {
	#name : 'OPBPMNBoundaryEventSimulator',
	#superclass : 'OPBPMNNodeSimulator',
	#category : 'OpenPonk-BPMN-Simulation-Simulation',
	#package : 'OpenPonk-BPMN-Simulation',
	#tag : 'Simulation'
}

{ #category : 'initialization' }
OPBPMNBoundaryEventSimulator class >> typeMapping [

	^ Dictionary new
		  at: OPBPMNNodeType Escalation put: OPBPMNNodeType EscalationThrow;
		  at: OPBPMNNodeType CatchCompensation
		  put: OPBPMNNodeType CompensationThrow;
		  at: OPBPMNNodeType Signal put: OPBPMNNodeType SignalThrow;
		  at: OPBPMNNodeType Multiple put: OPBPMNNodeType MultipleThrow;
		  at: OPBPMNNodeType Error put: OPBPMNNodeType Error;
		  yourself
]

{ #category : 'private' }
OPBPMNBoundaryEventSimulator >> clearHostTokens [

	| host innerModels |
	host := self model owner.
	(host isKindOf: OPBPMNSubProcessModel) ifFalse: [ ^ self ].
	innerModels := IdentitySet new.
	host elements
		reject: [ :each | (each isKindOf: OPBPMNBoundaryEventModel) and: [ each owner = host ] ]
		thenDo: [ :eachChild | innerModels addAll: eachChild withAllElements ].
	diagramSimulator elementsDo: [ :eachSimulator |
		(innerModels includes: eachSimulator model) ifTrue: [ eachSimulator bpmnTokens: 0 ] ]
]

{ #category : 'private' }
OPBPMNBoundaryEventSimulator >> compensationScopeElements [

	| current |
	current := self model owner owner.
	[ current isNotNil ] whileTrue: [
			((current isKindOf: OPBPMNSubProcessModel) or: [ current isKindOf: OPBPMNPoolModel ]) ifTrue: [ ^ current allElements ].
			current := current owner ].
	^ self model rootOwner allElements
]

{ #category : 'creation' }
OPBPMNBoundaryEventSimulator >> loadConnectedItems [
	"loads and/or connects appropriate tokens and elements"

	| eventType |
	super loadConnectedItems.

	eventType := self class typeMapping at: self model type ifAbsent: [ ^ self ].

	self triggerScopeElements
		select: [ :each |
			((each isKindOf: OPBPMNIntermediateEventModel) or: [ each isKindOf: OPBPMNEndEventModel ]) and: [ each type = eventType ] ]
		thenDo: [ :each |
				(diagramSimulator simulatorOf: each)
					when: OPSimulatorWillDoAction
					do: [ :event |
							self bpmnTokens: event simulator bpmnTokens.
							self model isNonInterrupting ifFalse: [
									event simulator bpmnTokens: 0.
									self clearHostTokens ] ]
					for: self ]
]

{ #category : 'private' }
OPBPMNBoundaryEventSimulator >> triggerScopeElements [

	| eventType |
	eventType := self model type.
	(eventType = OPBPMNNodeType Error or: [ eventType = OPBPMNNodeType Escalation ]) ifTrue: [ ^ self model owner allElements ].
	eventType = OPBPMNNodeType CatchCompensation ifTrue: [ ^ self compensationScopeElements ].
	^ self model rootOwner allElements
]
