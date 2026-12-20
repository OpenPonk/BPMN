"
Verifies BPMN domain model printing, node and edge predicates, containment queries, and association/flow mutation idempotency.
"
Class {
	#name : 'OPBPMNModelTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-BPMN-Tests-Models',
	#package : 'OpenPonk-BPMN-Tests',
	#tag : 'Models'
}

{ #category : 'tests' }
OPBPMNModelTest >> testActivityModelPrintTypeForAllTypes [

	| activityModel expectedByType |
	expectedByType := {
		                  (OPBPMNNodeType Service -> 'serviceTask').
		                  (OPBPMNNodeType User -> 'userTask').
		                  (OPBPMNNodeType Manual -> 'manualTask').
		                  (OPBPMNNodeType Send -> 'sendTask').
		                  (OPBPMNNodeType Receive -> 'receiveTask').
		                  (OPBPMNNodeType None -> 'task') }.
	expectedByType do: [ :eachPair |
			activityModel := OPBPMNActivityModel new type: eachPair key.
			self assert: activityModel printType equals: eachPair value ]
]

{ #category : 'tests' }
OPBPMNModelTest >> testAddAndRemoveAssociationAreIdempotent [

	| taskModel annotationModel associationModel |
	taskModel := OPBPMNActivityModel new name: 'Task'.
	annotationModel := OPBPMNAnnotationModel new text: 'Note'.
	associationModel := OPBPMNAssociationModel from: annotationModel to: taskModel.

	annotationModel addAssociation: associationModel.
	annotationModel addAssociation: associationModel.
	self assert: annotationModel associations size equals: 1.

	annotationModel removeAssociation: associationModel.
	annotationModel removeAssociation: associationModel.
	self assertEmpty: annotationModel associations
]

{ #category : 'tests' }
OPBPMNModelTest >> testAddAndRemoveFlowAreIdempotent [

	| sourceTask targetTask flowModel |
	sourceTask := OPBPMNActivityModel new name: 'Source'.
	targetTask := OPBPMNActivityModel new name: 'Target'.
	flowModel := OPBPMNFlowModel from: sourceTask to: targetTask.

	sourceTask addFlow: flowModel.
	sourceTask addFlow: flowModel.
	self assert: sourceTask flows size equals: 1.

	sourceTask removeFlow: flowModel.
	sourceTask removeFlow: flowModel.
	self assertEmpty: sourceTask flows
]

{ #category : 'tests' }
OPBPMNModelTest >> testFlowAssociationsLifecycleAndCascadeRemoval [

	| sourceTask targetTask annotationModel flowModel associationFromFlow associationToFlow |
	sourceTask := OPBPMNActivityModel new name: 'Source'.
	targetTask := OPBPMNActivityModel new name: 'Target'.
	annotationModel := OPBPMNAnnotationModel new text: 'Flow Note'.
	flowModel := OPBPMNFlowModel from: sourceTask to: targetTask.
	sourceTask addFlow: flowModel.
	targetTask addFlow: flowModel.

	self assertEmpty: flowModel associations.
	self assertEmpty: flowModel incoming.
	self assertEmpty: flowModel outgoing.
	self assertEmpty: flowModel edges.
	self assertEmpty: flowModel relatedElements.
	self deny: (flowModel has: annotationModel) description: 'Flow must not report unrelated element in has:'.

	flowModel removeAssociation: OPBPMNAssociationModel new.
	self assertEmpty: flowModel associations.

	associationFromFlow := OPBPMNAssociationModel from: flowModel to: annotationModel.
	flowModel addAssociation: associationFromFlow.
	flowModel addAssociation: associationFromFlow.
	annotationModel addAssociation: associationFromFlow.

	self assert: flowModel associations size equals: 1.
	self assert: associationFromFlow owner identicalTo: flowModel.
	self assertCollection: flowModel outgoing hasSameElements: { associationFromFlow }.
	self assertEmpty: flowModel incoming.
	self assertCollection: flowModel edges hasSameElements: { associationFromFlow }.
	self assertCollection: flowModel relatedElements hasSameElements: { associationFromFlow }.
	self assert: (flowModel has: associationFromFlow) description: 'Flow must report true for attached association'.
	self assertCollection: flowModel allElements includesAll: { associationFromFlow }.

	associationToFlow := OPBPMNAssociationModel from: annotationModel to: flowModel.
	annotationModel addAssociation: associationToFlow.
	flowModel addAssociation: associationToFlow.

	self assert: associationToFlow owner identicalTo: annotationModel.
	self assertCollection: flowModel incoming hasSameElements: { associationToFlow }.
	self assertCollection: flowModel relatedElements hasSameElements: {
			associationFromFlow.
			associationToFlow }.

	flowModel removeAssociation: OPBPMNAssociationModel new.
	self assert: flowModel associations size equals: 2.

	flowModel remove: associationFromFlow.
	self assertCollection: flowModel associations hasSameElements: { associationToFlow }.
	self assertCollection: annotationModel associations hasSameElements: { associationToFlow }.

	flowModel removeFrom: sourceTask.
	self assertEmpty: flowModel associations.
	self assertEmpty: annotationModel associations.
	self assert: (flowModel instVarNamed: #associations) identicalTo: nil
]

{ #category : 'tests' }
OPBPMNModelTest >> testFlowEnclosingPoolResolvesFromSourceAndOwnerFallback [

	| bpmnModel poolModel laneModel sourceTask targetTask flowModel detachedFlow |
	bpmnModel := OPBPMNModel named: 'Process'.
	poolModel := OPBPMNPoolModel new name: 'Pool'.
	laneModel := OPBPMNLaneModel new name: 'Lane'.
	sourceTask := OPBPMNActivityModel new name: 'Task A'.
	targetTask := OPBPMNActivityModel new name: 'Task B'.
	bpmnModel add: poolModel.
	poolModel addLane: laneModel.
	laneModel
		add: sourceTask;
		add: targetTask.
	flowModel := OPBPMNFlowModel from: sourceTask to: targetTask.
	sourceTask addFlow: flowModel.
	targetTask addFlow: flowModel.

	self assert: flowModel enclosingPool identicalTo: poolModel.

	detachedFlow := OPBPMNFlowModel new.
	detachedFlow addedTo: sourceTask.
	self assert: detachedFlow enclosingPool identicalTo: poolModel
]

{ #category : 'tests' }
OPBPMNModelTest >> testGatewayModelPrintTypeForAllTypes [

	| gatewayModel expectedByType |
	expectedByType := {
		                  (OPBPMNNodeType Parallel -> 'parallelGateway').
		                  (OPBPMNNodeType Inclusive -> 'inclusiveGateway').
		                  (OPBPMNNodeType Exclusive -> 'exclusiveGateway').
		                  (OPBPMNNodeType ExclusiveEmpty -> 'exclusiveGateway').
		                  (OPBPMNNodeType Complex -> 'complexGateway').
		                  (OPBPMNNodeType Eventbased -> 'eventBasedGateway').
		                  (OPBPMNNodeType None -> 'exclusiveGateway') }.
	expectedByType do: [ :eachPair |
			gatewayModel := OPBPMNGatewayModel new type: eachPair key.
			self assert: gatewayModel printType equals: eachPair value ]
]

{ #category : 'tests' }
OPBPMNModelTest >> testLaneModelPrintType [

	self assert: OPBPMNLaneModel new printType equals: 'lane'
]

{ #category : 'tests' }
OPBPMNModelTest >> testNodeAndEdgePredicatesAndEdgesAccessors [

	| bpmnModel sourceTask targetTask annotationModel flowModel associationModel |
	bpmnModel := OPBPMNModel named: 'Predicates'.
	sourceTask := OPBPMNActivityModel new name: 'Source'.
	targetTask := OPBPMNActivityModel new name: 'Target'.
	annotationModel := OPBPMNAnnotationModel new text: 'Note'.
	flowModel := OPBPMNFlowModel from: sourceTask to: targetTask.
	associationModel := OPBPMNAssociationModel from: annotationModel to: sourceTask.
	bpmnModel
		add: sourceTask;
		add: targetTask;
		add: flowModel.
	sourceTask
		addFlow: flowModel;
		addAssociation: associationModel.
	annotationModel addAssociation: associationModel.

	self assert: sourceTask isNode description: 'BPMN node model must answer true to isNode'.
	self deny: sourceTask isEdge description: 'BPMN node model must answer false to isEdge'.
	self assert: flowModel isEdge description: 'BPMN edge model must answer true to isEdge'.
	self deny: flowModel isNode description: 'BPMN edge model must answer false to isNode'.
	self assertCollection: bpmnModel nodes hasSameElements: {
			sourceTask.
			targetTask }.
	self assertCollection: bpmnModel edges hasSameElements: { flowModel }.
	self assertCollection: annotationModel edges hasSameElements: { associationModel }.
	self assertCollection: sourceTask edges hasSameElements: {
			associationModel.
			flowModel }
]

{ #category : 'tests' }
OPBPMNModelTest >> testRelatedElementsPreservesOrderAndDeduplicates [

	| activityA activityB laneModel annotation1 annotation2 flow1 flow2 selfLoopFlow assoc1 assoc2 assoc3 flowAssoc1 flowAssoc2 expectedActivityRelated |
	activityA := OPBPMNActivityModel new name: 'A'.
	activityB := OPBPMNActivityModel new name: 'B'.
	laneModel := OPBPMNLaneModel new name: 'Lane'.
	annotation1 := OPBPMNAnnotationModel new text: 'N1'.
	annotation2 := OPBPMNAnnotationModel new text: 'N2'.

	flow1 := OPBPMNFlowModel from: activityB to: activityA.
	flow2 := OPBPMNFlowModel from: activityA to: activityB.
	selfLoopFlow := OPBPMNFlowModel from: activityA to: activityA.
	{
		flow1.
		flow2.
		selfLoopFlow } do: [ :eachFlow |
			eachFlow source addFlow: eachFlow.
			eachFlow target == eachFlow source ifFalse: [ eachFlow target addFlow: eachFlow ] ].

	assoc1 := OPBPMNAssociationModel new
		          source: annotation1;
		          target: activityA;
		          yourself.
	assoc2 := OPBPMNAssociationModel new
		          source: activityA;
		          target: annotation2;
		          yourself.
	assoc3 := OPBPMNAssociationModel new
		          source: annotation1;
		          target: laneModel;
		          yourself.
	activityA
		addAssociation: assoc1;
		addAssociation: assoc2.
	laneModel addAssociation: assoc3.

	flowAssoc1 := OPBPMNAssociationModel new
		              source: annotation1;
		              target: flow1;
		              yourself.
	flowAssoc2 := OPBPMNAssociationModel new
		              source: flow1;
		              target: annotation2;
		              yourself.
	flow1
		addAssociation: flowAssoc1;
		addAssociation: flowAssoc2.

	expectedActivityRelated := {
		                           assoc1.
		                           flow1.
		                           selfLoopFlow.
		                           assoc2.
		                           flow2 }.
	self assert: activityA relatedElements isSequenceable description: 'Semantic node relatedElements must be sequenceable'.
	self assert: activityA relatedElements asArray equals: expectedActivityRelated.
	self assert: laneModel relatedElements isSequenceable description: 'Lane relatedElements must be sequenceable'.
	self assert: laneModel relatedElements asArray equals: { assoc3 }.
	self assert: flow1 relatedElements isSequenceable description: 'Flow relatedElements must be sequenceable'.
	self assert: flow1 relatedElements asArray equals: {
			flowAssoc1.
			flowAssoc2 }
]

{ #category : 'tests' }
OPBPMNModelTest >> testSemanticNodeHasChecksAssociationsAndFlows [

	| sourceTask targetTask annotationModel flowModel associationModel unrelatedTask |
	sourceTask := OPBPMNActivityModel new name: 'Source'.
	targetTask := OPBPMNActivityModel new name: 'Target'.
	unrelatedTask := OPBPMNActivityModel new name: 'Other'.
	annotationModel := OPBPMNAnnotationModel new text: 'Note'.
	flowModel := OPBPMNFlowModel from: sourceTask to: targetTask.
	associationModel := OPBPMNAssociationModel from: annotationModel to: sourceTask.
	sourceTask
		addFlow: flowModel;
		addAssociation: associationModel.

	self assert: (sourceTask has: flowModel) description: 'Semantic node must report true for attached flow'.
	self assert: (sourceTask has: associationModel) description: 'Semantic node must report true for attached association'.
	self deny: (sourceTask has: unrelatedTask) description: 'Semantic node must report false for unrelated element'
]
