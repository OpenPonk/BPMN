"
Model-level validation rule evaluating process-wide structural constraints across root models, pools, and expanded sub-processes: presence of at least one activity (PR02), containment of process elements inside pools when pools exist (PR04), and presence of start and end events (PR07).
"
Class {
	#name : 'OPBPMNPR2347ProcessErrors',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNPR2347ProcessErrors class >> documentationAnchor [

	^ 'process-pool'
]

{ #category : 'accessing' }
OPBPMNPR2347ProcessErrors class >> targetClass [

	^ OPBPMNModel
]

{ #category : 'private' }
OPBPMNPR2347ProcessErrors >> isActivityNode: aModelObject [

	^ (aModelObject isKindOf: OPBPMNActivityModel) or: [
		  (aModelObject isKindOf: OPBPMNSubProcessModel) or: [ aModelObject isKindOf: OPBPMNCollapsedSubProcessModel ] ]
]

{ #category : 'private' }
OPBPMNPR2347ProcessErrors >> validateExpandedSubProcessesIn: aValidateModel into: aCollection [

	| subProcesses |
	subProcesses := aValidateModel allElements select: [ :eachElement |
		                (eachElement isKindOf: OPBPMNSubProcessModel) and: [ eachElement type ~= OPBPMNNodeType MarkerAdhoc ] ].
	subProcesses do: [ :eachSubProcess |
			| innerElements |
			innerElements := eachSubProcess elements reject: [ :eachChild |
				                 (eachChild isKindOf: OPBPMNEdgeModel) or: [ eachChild isKindOf: OPBPMNBoundaryEventModel ] ].
			self validateProcessElements: innerElements forTarget: eachSubProcess into: aCollection ]
]

{ #category : 'validating' }
OPBPMNPR2347ProcessErrors >> validateObject: anObject inModel: aModelContext [

	| results directObjects pools rootElements rootProcessElements whiteBoxPools hasBlackBoxCollaboration |
	results := OrderedCollection new.
	directObjects := anObject nodes.
	pools := directObjects select: [ :eachObject | eachObject isKindOf: OPBPMNPoolModel ].
	rootElements := directObjects reject: [ :eachObject | eachObject isKindOf: OPBPMNPoolModel ].
	rootProcessElements := rootElements select: [ :eachObject |
		                       (eachObject isKindOf: OPBPMNFlowNodeModel) or: [ eachObject isKindOf: OPBPMNDataObjectModel ] ].

	self validateExpandedSubProcessesIn: anObject into: results.

	pools ifEmpty: [
			self validateProcessElements: rootProcessElements forTarget: anObject into: results.
			^ results ].

	rootProcessElements ifNotEmpty: [
		results add: (self warningFor: anObject code: 'PR04' detail: 'if diagram contains Pool, all elements should be inside of Pool.') ].

	whiteBoxPools := pools reject: [ :eachPool | eachPool isBlackBox ].
	(whiteBoxPools isEmpty and: [ rootProcessElements isEmpty ]) ifTrue: [
			hasBlackBoxCollaboration := pools size > 1 and: [
					                            pools anySatisfy: [ :eachPool |
						                            eachPool incoming , eachPool outgoing anySatisfy: [ :eachEdge |
							                            eachEdge isKindOf: OPBPMNMessageFlowModel ] ] ].
			hasBlackBoxCollaboration ifFalse: [
				pools do: [ :eachEmptyPool | self validateProcessElements: #(  ) forTarget: eachEmptyPool into: results ] ].
			^ results ].

	whiteBoxPools do: [ :eachPool |
			| poolTopLevelElements |
			poolTopLevelElements := (eachPool elements reject: [ :eachChild | eachChild isKindOf: OPBPMNLaneModel ])
			                        , (eachPool lanes flatCollect: [ :eachLane | eachLane elements ]).
			self validateProcessElements: poolTopLevelElements forTarget: eachPool into: results ].
	^ results
]

{ #category : 'private' }
OPBPMNPR2347ProcessErrors >> validateProcessElements: aCollectionOfElements forTarget: aTargetModel into: aCollection [

	| hasAnyActivity hasStartEvent hasEndEvent |
	hasAnyActivity := aCollectionOfElements anySatisfy: [ :eachElement | self isActivityNode: eachElement ].
	hasStartEvent := aCollectionOfElements anySatisfy: [ :eachElement | eachElement isKindOf: OPBPMNStartEventModel ].
	hasEndEvent := aCollectionOfElements anySatisfy: [ :eachElement | eachElement isKindOf: OPBPMNEndEventModel ].
	hasAnyActivity ifFalse: [ aCollection add: (self errorFor: aTargetModel code: 'PR02' detail: 'must have at least one Activity.') ].
	(hasStartEvent and: [ hasEndEvent ]) ifFalse: [
			aCollection add:
				(self warningFor: aTargetModel code: 'PR07' detail: 'should contain at least one Start Event and at least one End Event.') ]
]
