"
Verifies semantic and structural validation rules for BPMN models, covering pool containment, gateway branching, boundary events, and message flows.
"
Class {
	#name : 'OPBPMNValidationComprehensiveRulesTest',
	#superclass : 'TestCase',
	#instVars : [
		'controller',
		'model'
	],
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNValidationComprehensiveRulesTest >> setUp [
	super setUp.
	controller := OPBPMNModelValidator new.
	model := OPBPMNModel new
]

{ #category : 'running' }
OPBPMNValidationComprehensiveRulesTest >> tearDown [
	controller := nil.
	model := nil.
	super tearDown
]

{ #category : 'tests - activities' }
OPBPMNValidationComprehensiveRulesTest >> testAN06TriggeredWhenSingleConditionalFlowHasAlsoAssociation [

	| task targetTask condFlow annotation association results |
	task := OPBPMNActivityModel new name: 'Task'.
	targetTask := OPBPMNActivityModel new name: 'Target'.
	condFlow := (OPBPMNFlowModel from: task to: targetTask)
		            type: 'Conditional';
		            yourself.
	task addFlow: condFlow.
	annotation := OPBPMNAnnotationModel new text: 'Note'.
	association := OPBPMNAssociationModel new.
	association source: task.
	association target: annotation.
	task addAssociation: association.
	results := OPBPMNAN06OnlyConditionalFlow validate: task inModel: model.
	self assert: results size equals: 1.
	self assert: results first rule class identicalTo: OPBPMNAN06OnlyConditionalFlow.
	self assert: results first objectReference identicalTo: task.
	self assert: results first severity equals: 'Error'
]

{ #category : 'tests - activities' }
OPBPMNValidationComprehensiveRulesTest >> testAN07AllowsDataObjectAndAnnotationAssociatedWithFlows [

	| poolA poolB startA sendTask endA flow1 flow2 receiveStart taskB endB flow3 flow4 messageFlow dataObjectToFlow flowToDataObject annotationToFlow flowToAnnotation rootAnnotation dataObjectOnlyAnnotated orphanNote results an07Targets |
	poolA := OPBPMNPoolModel new
		         name: 'Sender';
		         yourself.
	startA := OPBPMNStartEventModel new
		          name: 'Start A';
		          yourself.
	sendTask := OPBPMNActivityModel new
		            name: 'Send Order';
		            type: OPBPMNNodeType Send;
		            yourself.
	endA := OPBPMNEndEventModel new
		        name: 'End A';
		        yourself.
	flow1 := OPBPMNFlowModel from: startA to: sendTask.
	flow2 := OPBPMNFlowModel from: sendTask to: endA.
	startA addFlow: flow1.
	sendTask
		addFlow: flow1;
		addFlow: flow2.
	endA addFlow: flow2.

	poolB := OPBPMNPoolModel new
		         name: 'Receiver';
		         yourself.
	receiveStart := OPBPMNStartEventModel new
		                name: 'Order Received';
		                type: OPBPMNNodeType Receive;
		                yourself.
	taskB := OPBPMNActivityModel new
		         name: 'Handle Order';
		         yourself.
	endB := OPBPMNEndEventModel new
		        name: 'End B';
		        yourself.
	flow3 := OPBPMNFlowModel from: receiveStart to: taskB.
	flow4 := OPBPMNFlowModel from: taskB to: endB.
	receiveStart addFlow: flow3.
	taskB
		addFlow: flow3;
		addFlow: flow4.
	endB addFlow: flow4.

	messageFlow := OPBPMNMessageFlowModel from: sendTask to: receiveStart.
	messageFlow name: 'Order'.
	sendTask addFlow: messageFlow.
	receiveStart addFlow: messageFlow.

	dataObjectToFlow := OPBPMNDataObjectModel new
		                    name: 'Data To Flow';
		                    yourself.
	flowToDataObject := OPBPMNDataObjectModel new
		                    name: 'Flow To Data';
		                    yourself.
	annotationToFlow := OPBPMNAnnotationModel new
		                    text: 'Note To Flow';
		                    yourself.
	flowToAnnotation := OPBPMNAnnotationModel new
		                    text: 'Flow To Note';
		                    yourself.
	rootAnnotation := OPBPMNAnnotationModel new
		                  text: 'Message Note';
		                  yourself.
	dataObjectOnlyAnnotated := OPBPMNDataObjectModel new
		                           name: 'Only Annotated Data';
		                           yourself.
	orphanNote := OPBPMNAnnotationModel new
		              text: 'Note On Data';
		              yourself.

	{
		(OPBPMNAssociationModel from: dataObjectToFlow to: flow1).
		(OPBPMNAssociationModel from: flow2 to: flowToDataObject).
		(OPBPMNAssociationModel from: annotationToFlow to: flow1).
		(OPBPMNAssociationModel from: flow2 to: flowToAnnotation).
		(OPBPMNAssociationModel from: rootAnnotation to: messageFlow).
		(OPBPMNAssociationModel from: orphanNote to: dataObjectOnlyAnnotated) } do: [ :eachAssociation |
			eachAssociation source addAssociation: eachAssociation.
			eachAssociation target addAssociation: eachAssociation ].

	poolA
		add: startA;
		add: sendTask;
		add: endA;
		add: dataObjectToFlow;
		add: flowToDataObject;
		add: annotationToFlow;
		add: flowToAnnotation;
		add: dataObjectOnlyAnnotated;
		add: orphanNote.
	poolB
		add: receiveStart;
		add: taskB;
		add: endB.
	model
		add: poolA;
		add: poolB;
		add: rootAnnotation.

	results := controller validate: model.
	an07Targets := results warnings select: [ :each | each messageText includesSubstring: 'AN07' ] thenCollect: #objectReference.
	self assertCollection: an07Targets hasSameElements: { dataObjectOnlyAnnotated }.
	self
		deny: (results warnings anySatisfy: [ :each | each messageText includesSubstring: 'PR04' ])
		description: 'Root annotation on Message Flow must not trigger PR04 warning'
]

{ #category : 'tests - activities' }
OPBPMNValidationComprehensiveRulesTest >> testAN07ValidateClassReturnsNodeModel [

	self assert: OPBPMNAN07UnconnectedArtifactOrData targetClass identicalTo: OPBPMNNodeModel
]

{ #category : 'tests - pools' }
OPBPMNValidationComprehensiveRulesTest >> testBlackBoxPoolWithAnnotationRemainsBlackBoxAndDoesNotTriggerPR02OrPR05 [
	| poolCustomer poolVendor annotation msgFlow results |
	poolCustomer := OPBPMNPoolModel new name: 'Customer'.
	annotation := OPBPMNAnnotationModel new text: 'External B2B partner'.
	poolCustomer add: annotation.
	poolVendor := OPBPMNPoolModel new name: 'Vendor'.
	msgFlow := (OPBPMNMessageFlowModel from: poolCustomer to: poolVendor)
		name: 'Order';
		yourself.
	poolCustomer addFlow: msgFlow.
	poolVendor addFlow: msgFlow.
	model add: poolCustomer; add: poolVendor.

	self
		assert: poolCustomer isBlackBox
		description: 'Pool containing only an annotation must still be recognized as a Black-Box pool'.
	results := controller validate: model.
	self
		deny: (results hasErrorsFor: poolCustomer)
		description: 'Black-Box pool with annotation must not trigger PR02 or PR06 errors'.
	self
		deny: (results hasErrorsFor: poolVendor)
		description: 'Target Black-Box pool must not trigger PR05 error'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testBoundaryErrorAndEscalationSiblingsInSubProcessPassBE03AndBE04 [

	| sub1 sub2 errorBoundary errorEnd escalationBoundary1 escalationEnd escalationBoundary2 escalationIntermediate results |
	sub1 := OPBPMNSubProcessModel new name: 'Sub With End Siblings'.
	errorEnd := OPBPMNEndEventModel new
		            name: 'Throw Error';
		            type: OPBPMNNodeType Error;
		            yourself.
	escalationEnd := OPBPMNEndEventModel new
		                 name: 'Throw Escalation End';
		                 type: OPBPMNNodeType EscalationThrow;
		                 yourself.
	errorBoundary := OPBPMNBoundaryEventModel new
		                 name: 'Catch Error';
		                 type: OPBPMNNodeType Error;
		                 yourself.
	escalationBoundary1 := OPBPMNBoundaryEventModel new
		                       name: 'Catch Escalation 1';
		                       type: OPBPMNNodeType Escalation;
		                       yourself.
	sub1
		add: errorEnd;
		add: escalationEnd;
		add: errorBoundary;
		add: escalationBoundary1.

	sub2 := OPBPMNSubProcessModel new name: 'Sub With Intermediate Escalation'.
	escalationIntermediate := OPBPMNIntermediateEventModel new
		                          name: 'Throw Escalation Mid';
		                          type: OPBPMNNodeType EscalationThrow;
		                          yourself.
	escalationBoundary2 := OPBPMNBoundaryEventModel new
		                       name: 'Catch Escalation 2';
		                       type: OPBPMNNodeType Escalation;
		                       yourself.
	sub2
		add: escalationIntermediate;
		add: escalationBoundary2.
	model
		add: sub1;
		add: sub2.

	results := controller validate: model.
	self
		deny: (results warnings anySatisfy: [ :each | each messageText includesSubstring: 'BE03' ])
		description: 'Error boundary event with matching Error End Event in SubProcess must not trigger BE03'.
	self
		deny: (results warnings anySatisfy: [ :each | each messageText includesSubstring: 'BE04' ])
		description: 'Escalation boundary events with matching EscalationThrow End or Intermediate Event must not trigger BE04'
]

{ #category : 'tests - controller' }
OPBPMNValidationComprehensiveRulesTest >> testBoundaryEventAttachedToActivityIsValidated [
	| task boundaryEvent results |
	task := OPBPMNActivityModel new name: 'Task'.
	boundaryEvent := OPBPMNBoundaryEventModel new name: 'Boundary Error'.
	boundaryEvent type: OPBPMNNodeType Error.
	task add: boundaryEvent.
	model add: task.
	results := controller validate: model.
	self
		assert: (results hasErrorsFor: boundaryEvent)
		description: 'Boundary event attached to activity must be validated by validation controller'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testBoundaryEventMessageFlowValidationRules [

	| pool task receiveBoundaryWithoutMsg receiveBoundaryWithMsg timerBoundaryWithMsg resultsMissing resultsValid |
	pool := OPBPMNPoolModel new name: 'External'.
	task := OPBPMNActivityModel new name: 'Task'.
	receiveBoundaryWithoutMsg := OPBPMNBoundaryEventModel new
		                             name: 'Msg Catch Missing';
		                             type: OPBPMNNodeType Receive;
		                             yourself.
	receiveBoundaryWithMsg := OPBPMNBoundaryEventModel new
		                          name: 'Msg Catch Valid';
		                          type: OPBPMNNodeType Receive;
		                          yourself.
	receiveBoundaryWithMsg addFlow: (OPBPMNMessageFlowModel from: pool to: receiveBoundaryWithMsg).
	timerBoundaryWithMsg := OPBPMNBoundaryEventModel new
		                        name: 'Timer With Msg';
		                        type: OPBPMNNodeType Timer;
		                        yourself.
	timerBoundaryWithMsg addFlow: (OPBPMNMessageFlowModel from: pool to: timerBoundaryWithMsg).
	task
		add: receiveBoundaryWithoutMsg;
		add: receiveBoundaryWithMsg;
		add: timerBoundaryWithMsg.
	model
		add: task;
		add: pool.

	resultsMissing := controller validate: model.
	self
		assert: (resultsMissing hasWarningsFor: receiveBoundaryWithoutMsg)
		description: 'Receive boundary event without incoming message flow must produce validation warning'.
	self
		deny: (resultsMissing errors anySatisfy: [ :each |
				 each objectReference == receiveBoundaryWithoutMsg and: [ each messageText includesSubstring: 'IE01' ] ])
		description: 'Receive boundary event without incoming message flow must not produce IE01 error'.
	resultsValid := resultsMissing warnings select: [ :each |
		                each objectReference == receiveBoundaryWithMsg and: [ each messageText includesSubstring: 'IE01' ] ].
	self assertEmpty: resultsValid.
	self
		assert: (resultsMissing errors anySatisfy: [ :each |
				 each objectReference == timerBoundaryWithMsg and: [ (each messageText includesSubstring: 'BE02') not ] ])
		description: 'Timer boundary event with incoming message flow must trigger IE03 message flow validation error'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testBoundaryEventWithDataFlowOrAssociationDoesNotTriggerBE02 [

	| boundaryEvent task dataObject flow dataFlow results |
	boundaryEvent := OPBPMNBoundaryEventModel new name: 'Timer'.
	boundaryEvent type: OPBPMNNodeType Timer.
	task := OPBPMNActivityModel new name: 'Task'.
	flow := OPBPMNFlowModel from: boundaryEvent to: task.
	boundaryEvent addFlow: flow.
	dataObject := OPBPMNDataObjectModel new name: 'Data'.
	dataFlow := OPBPMNDataFlowModel from: boundaryEvent to: dataObject.
	boundaryEvent addFlow: dataFlow.
	results := OPBPMNBE02OneSequenceFlow validate: boundaryEvent inModel: model.
	self assertEmpty: results
]

{ #category : 'tests - process' }
OPBPMNValidationComprehensiveRulesTest >> testCollaborationWithTwoPoolsDoesNotProducePR03Warning [
	| pool1 pool2 task1 task2 start1 start2 results |
	pool1 := OPBPMNPoolModel new name: 'Pool 1'.
	task1 := OPBPMNActivityModel new name: 'Task 1'.
	start1 := OPBPMNStartEventModel new name: 'Start 1'.
	pool1 add: start1; add: task1.
	pool2 := OPBPMNPoolModel new name: 'Pool 2'.
	task2 := OPBPMNActivityModel new name: 'Task 2'.
	start2 := OPBPMNStartEventModel new name: 'Start 2'.
	pool2 add: start2; add: task2.
	model add: pool1; add: pool2.
	results := controller validate: model.
	self
		deny: (results warnings anySatisfy: [ :each | each messageText includesSubstring: 'PR03' ])
		description: 'Valid collaboration with multiple pools must not produce PR03 warning'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testCompensationBoundaryEventAndCompensationActivityValidationRules [

	| task compBoundaryUnconnected compBoundaryConnected compTask validAssoc invalidSeqFlow targetTask resultsUnconnected resultsValid resultsWithSeqFlow |
	task := OPBPMNActivityModel new name: 'Main Task'.
	compBoundaryUnconnected := OPBPMNBoundaryEventModel new
		                           name: 'Unconnected Comp';
		                           type: OPBPMNNodeType CatchCompensation;
		                           yourself.
	compBoundaryConnected := OPBPMNBoundaryEventModel new
		                         name: 'Connected Comp';
		                         type: OPBPMNNodeType CatchCompensation;
		                         yourself.
	compTask := OPBPMNActivityModel new name: 'Undo Action'.
	validAssoc := OPBPMNAssociationModel new
		              source: compBoundaryConnected;
		              target: compTask;
		              associationDirection: OPBPMNAssociationModel associationDirectionOne;
		              yourself.
	compBoundaryConnected addAssociation: validAssoc.
	compTask addAssociation: validAssoc.

	resultsUnconnected := OPBPMNBE02OneSequenceFlow validate: compBoundaryUnconnected inModel: model.
	self assert: resultsUnconnected size equals: 1.
	self assert: resultsUnconnected first rule class identicalTo: OPBPMNBE02OneSequenceFlow.
	self assert: resultsUnconnected first objectReference identicalTo: compBoundaryUnconnected.
	self assert: resultsUnconnected first severity equals: 'Error'.

	resultsValid := (OPBPMNBE02OneSequenceFlow validate: compBoundaryConnected inModel: model)
	                , (OPBPMNAN01FlowNodeIncomingFlow validate: compTask inModel: model)
	                , (OPBPMNAN02FlowNodeOutgoingFlow validate: compTask inModel: model).
	self assertEmpty: resultsValid.

	targetTask := OPBPMNActivityModel new name: 'Next Task'.
	invalidSeqFlow := OPBPMNFlowModel from: compTask to: targetTask.
	compTask addFlow: invalidSeqFlow.
	resultsWithSeqFlow := (OPBPMNAN01FlowNodeIncomingFlow validate: compTask inModel: model)
	                      , (OPBPMNAN02FlowNodeOutgoingFlow validate: compTask inModel: model).
	self assert: resultsWithSeqFlow size equals: 1.
	self assert: resultsWithSeqFlow first rule class identicalTo: OPBPMNAN02FlowNodeOutgoingFlow.
	self assert: resultsWithSeqFlow first objectReference identicalTo: compTask.
	self assert: resultsWithSeqFlow first severity equals: 'Error'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testCompensationBoundaryEventToSubProcessAndCollapsedSubProcessPassesBE02AndIsCompensationActivity [

	| mainTask boundaryToSub boundaryToCollapsed subProcess collapsedSubProcess assocToSub assocToCollapsed results |
	mainTask := OPBPMNActivityModel new name: 'Main Task'.
	boundaryToSub := OPBPMNBoundaryEventModel new
		                 name: 'Compensate Sub';
		                 type: OPBPMNNodeType Compensation;
		                 yourself.
	boundaryToCollapsed := OPBPMNBoundaryEventModel new
		                       name: 'Compensate Collapsed';
		                       type: OPBPMNNodeType CatchCompensation;
		                       yourself.
	mainTask
		add: boundaryToSub;
		add: boundaryToCollapsed.
	subProcess := OPBPMNSubProcessModel new name: 'Compensation SubProcess'.
	collapsedSubProcess := OPBPMNCollapsedSubProcessModel new name: 'Compensation Collapsed'.
	assocToSub := OPBPMNAssociationModel new
		              source: boundaryToSub;
		              target: subProcess;
		              yourself.
	boundaryToSub addAssociation: assocToSub.
	subProcess addAssociation: assocToSub.
	assocToCollapsed := OPBPMNAssociationModel new
		                    source: boundaryToCollapsed;
		                    target: collapsedSubProcess;
		                    yourself.
	boundaryToCollapsed addAssociation: assocToCollapsed.
	collapsedSubProcess addAssociation: assocToCollapsed.
	model
		add: mainTask;
		add: subProcess;
		add: collapsedSubProcess.

	results := controller validate: model.
	self
		deny: (results errors anySatisfy: [ :each |
					 (each objectReference == boundaryToSub or: [ each objectReference == boundaryToCollapsed ]) and: [
						 each messageText includesSubstring: 'BE02' ] ])
		description: 'Compensation boundary events associated to SubProcess or CollapsedSubProcess must not trigger BE02'.
	self
		deny: (results errors anySatisfy: [ :each |
					 (each objectReference == subProcess or: [ each objectReference == collapsedSubProcess ]) and: [
						 (each messageText includesSubstring: 'AN01') or: [ each messageText includesSubstring: 'AN02' ] ] ])
		description: 'Compensation SubProcess targets must not trigger AN01 or AN02'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testCompensationBoundaryEventWithOutgoingSequenceFlowTriggersBE02Error [

	| boundaryEvent targetTask seqFlow results |
	boundaryEvent := OPBPMNBoundaryEventModel new
		                 name: 'Comp';
		                 type: OPBPMNNodeType CatchCompensation;
		                 yourself.
	targetTask := OPBPMNActivityModel new name: 'Handler'.
	seqFlow := OPBPMNFlowModel from: boundaryEvent to: targetTask.
	boundaryEvent addFlow: seqFlow.
	results := OPBPMNBE02OneSequenceFlow validate: boundaryEvent inModel: model.
	self assert: results size equals: 1.
	self assert: results first rule class identicalTo: OPBPMNBE02OneSequenceFlow.
	self assert: results first objectReference identicalTo: boundaryEvent.
	self assert: results first severity equals: 'Error'
]

{ #category : 'tests - activities' }
OPBPMNValidationComprehensiveRulesTest >> testCompensationSubProcessDoesNotTriggerAN01OrAN02Errors [

	| compSubProcess adHocSubProcess innerTask results |
	compSubProcess := OPBPMNCollapsedSubProcessModel new
		                  name: 'Compensate Order';
		                  type: OPBPMNNodeType MarkerCompensation;
		                  yourself.
	adHocSubProcess := OPBPMNSubProcessModel new
		                   name: 'AdHoc Group';
		                   type: OPBPMNNodeType MarkerAdhoc;
		                   yourself.
	innerTask := OPBPMNActivityModel new name: 'AdHoc Task'.
	adHocSubProcess add: innerTask.

	results := (OPBPMNAN01FlowNodeIncomingFlow validate: compSubProcess inModel: model)
	           , (OPBPMNAN02FlowNodeOutgoingFlow validate: compSubProcess inModel: model)
	           , (OPBPMNAN01FlowNodeIncomingFlow validate: innerTask inModel: model)
	           , (OPBPMNAN02FlowNodeOutgoingFlow validate: innerTask inModel: model).
	self assertEmpty: results
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testEndEventOutgoingMessageFlowTriggersEE04ForInvalidTypeAndAllowsMultipleThrow [

	| pool1 pool2 plainEnd multipleThrowEnd invalidMessage validMessage results |
	pool1 := OPBPMNPoolModel new name: 'Sender'.
	pool2 := OPBPMNPoolModel new name: 'Receiver'.
	plainEnd := OPBPMNEndEventModel new name: 'Plain End'.
	multipleThrowEnd := OPBPMNEndEventModel new
		                    name: 'Multiple Throw End';
		                    type: OPBPMNNodeType MultipleThrow;
		                    yourself.
	pool1
		add: plainEnd;
		add: multipleThrowEnd.
	invalidMessage := OPBPMNMessageFlowModel from: plainEnd to: pool2.
	invalidMessage name: 'Unexpected'.
	plainEnd addFlow: invalidMessage.
	pool2 addFlow: invalidMessage.
	validMessage := OPBPMNMessageFlowModel from: multipleThrowEnd to: pool2.
	validMessage name: 'Broadcast'.
	multipleThrowEnd addFlow: validMessage.
	pool2 addFlow: validMessage.
	model
		add: pool1;
		add: pool2.

	results := controller validate: model.
	self
		assert:
		(results errors anySatisfy: [ :each |
			 each objectReference == plainEnd and: [ each messageText includesSubstring: 'EE04' ] ])
		description: 'None End Event with outgoing Message Flow must trigger EE04 error'.
	self
		deny: (results errors anySatisfy: [ :each |
				 each objectReference == multipleThrowEnd and: [ each messageText includesSubstring: 'EE04' ] ])
		description: 'MultipleThrow End Event with outgoing Message Flow must not trigger EE04 error'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testEndEventWithAssociationDoesNotTriggerEE04 [

	| endEvent annotation association results |
	endEvent := OPBPMNEndEventModel new name: 'End'.
	endEvent type: OPBPMNNodeType None.
	annotation := OPBPMNAnnotationModel new text: 'Note'.
	association := OPBPMNAssociationModel new.
	association source: endEvent.
	association target: annotation.
	endEvent addAssociation: association.
	results := OPBPMNEE04MessageOther validate: endEvent inModel: model.
	self assertEmpty: results
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testErrorBoundaryEventAttachedToTaskDoesNotTriggerBE03Warning [

	| task boundaryEvent results |
	task := OPBPMNActivityModel new name: 'Task'.
	boundaryEvent := OPBPMNBoundaryEventModel new name: 'Error Catch'.
	boundaryEvent type: OPBPMNNodeType Error.
	task add: boundaryEvent.
	results := OPBPMNBE03BoundaryErrorSibling validate: boundaryEvent inModel: model.
	self assertEmpty: results
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testEscalationBoundaryEventAttachedToTaskDoesNotTriggerBE04Warning [

	| task boundaryEvent results |
	task := OPBPMNActivityModel new name: 'Task'.
	boundaryEvent := OPBPMNBoundaryEventModel new name: 'Escalation Catch'.
	boundaryEvent type: OPBPMNNodeType Escalation.
	task add: boundaryEvent.
	results := OPBPMNBE04BoundaryEscalationSibling validate: boundaryEvent inModel: model.
	self assertEmpty: results
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testEscalationOrCompensationOrNonInterruptingStartEventAtTopLevelTriggersSE05Error [

	| escalationStart compStart nonInterruptingTimerStart subProcess validEscalationInSub resultsEscalation resultsComp resultsNonInterrupting resultsValidInSub |
	escalationStart := OPBPMNStartEventModel new
		                   name: 'Esc Start';
		                   type: OPBPMNNodeType Escalation;
		                   yourself.
	compStart := OPBPMNStartEventModel new
		             name: 'Comp Start';
		             type: OPBPMNNodeType Compensation;
		             yourself.
	nonInterruptingTimerStart := OPBPMNStartEventModel new
		                             name: 'NI Timer';
		                             type: OPBPMNNodeType Timer;
		                             isNonInterrupting: true;
		                             yourself.
	model
		add: escalationStart;
		add: compStart;
		add: nonInterruptingTimerStart.

	subProcess := OPBPMNSubProcessModel new name: 'Event SubProcess'.
	validEscalationInSub := OPBPMNStartEventModel new
		                        name: 'Sub Esc Start';
		                        type: OPBPMNNodeType Escalation;
		                        isNonInterrupting: true;
		                        yourself.
	subProcess add: validEscalationInSub.
	model add: subProcess.

	resultsEscalation := OPBPMNSE05Error validate: escalationStart inModel: model.
	resultsComp := OPBPMNSE05Error validate: compStart inModel: model.
	resultsNonInterrupting := OPBPMNSE05Error validate: nonInterruptingTimerStart inModel: model.
	resultsValidInSub := OPBPMNSE05Error validate: validEscalationInSub inModel: model.

	self assert: resultsEscalation size equals: 1.
	self assert: resultsEscalation first rule class identicalTo: OPBPMNSE05Error.
	self assert: resultsEscalation first objectReference identicalTo: escalationStart.
	self assert: resultsEscalation first severity equals: 'Error'.
	self assert: resultsComp size equals: 1.
	self assert: resultsComp first rule class identicalTo: OPBPMNSE05Error.
	self assert: resultsComp first objectReference identicalTo: compStart.
	self assert: resultsComp first severity equals: 'Error'.
	self assert: resultsNonInterrupting size equals: 1.
	self assert: resultsNonInterrupting first rule class identicalTo: OPBPMNSE05Error.
	self assert: resultsNonInterrupting first objectReference identicalTo: nonInterruptingTimerStart.
	self assert: resultsNonInterrupting first severity equals: 'Error'.
	self assertEmpty: resultsValidInSub
]

{ #category : 'tests - gateways' }
OPBPMNValidationComprehensiveRulesTest >> testEventBasedGatewayFollowedByLinkOrEscalationOrCompensationEventTriggersGW04Error [

	| gateway timerCatch linkCatch flow1 flow2 results |
	gateway := OPBPMNGatewayModel new
		           name: 'Event GW';
		           type: OPBPMNNodeType Eventbased;
		           yourself.
	timerCatch := OPBPMNIntermediateEventModel new
		              name: 'Timer';
		              type: OPBPMNNodeType Timer;
		              yourself.
	linkCatch := OPBPMNIntermediateEventModel new
		             name: 'Link';
		             type: OPBPMNNodeType Link;
		             yourself.
	flow1 := OPBPMNFlowModel from: gateway to: timerCatch.
	flow2 := OPBPMNFlowModel from: gateway to: linkCatch.
	gateway
		addFlow: flow1;
		addFlow: flow2.
	results := OPBPMNGW04Eventbased validate: gateway inModel: model.
	self assert: results size equals: 1.
	self assert: results first rule class identicalTo: OPBPMNGW04Eventbased.
	self assert: results first objectReference identicalTo: gateway.
	self assert: results first severity equals: 'Error'
]

{ #category : 'tests - gateways' }
OPBPMNValidationComprehensiveRulesTest >> testEventBasedGatewayFollowedByTimerCatchEventDoesNotTriggerGW04 [

	| gateway timerEvent1 timerEvent2 flow1 flow2 results |
	gateway := OPBPMNGatewayModel new name: 'Event Gateway'.
	gateway type: OPBPMNNodeType Eventbased.
	timerEvent1 := OPBPMNIntermediateEventModel new name: 'Timer 1'.
	timerEvent1 type: OPBPMNNodeType Timer.
	timerEvent2 := OPBPMNIntermediateEventModel new name: 'Timer 2'.
	timerEvent2 type: OPBPMNNodeType Timer.
	flow1 := OPBPMNFlowModel from: gateway to: timerEvent1.
	flow2 := OPBPMNFlowModel from: gateway to: timerEvent2.
	gateway
		addFlow: flow1;
		addFlow: flow2.
	results := OPBPMNGW04Eventbased validate: gateway inModel: model.
	self assertEmpty: results
]

{ #category : 'tests - gateways' }
OPBPMNValidationComprehensiveRulesTest >> testEventBasedGatewayRejectsMixingReceiveTaskAndMessageEventOrReceiveTaskWithBoundaryEventInGW04 [

	| gwMixed receiveTask msgCatchEvent gwBoundary receiveTaskWithBoundary boundaryTimer resultsMixed resultsBoundary |
	gwMixed := OPBPMNGatewayModel new
		           name: 'Event GW Mixed';
		           type: OPBPMNNodeType Eventbased;
		           yourself.
	receiveTask := OPBPMNActivityModel new
		               name: 'Receive Order';
		               type: OPBPMNNodeType Receive;
		               yourself.
	msgCatchEvent := OPBPMNIntermediateEventModel new
		                 name: 'Order Msg';
		                 type: OPBPMNNodeType Receive;
		                 yourself.
	gwMixed
		addFlow: (OPBPMNFlowModel from: gwMixed to: receiveTask);
		addFlow: (OPBPMNFlowModel from: gwMixed to: msgCatchEvent).

	gwBoundary := OPBPMNGatewayModel new
		              name: 'Event GW Boundary';
		              type: OPBPMNNodeType Eventbased;
		              yourself.
	receiveTaskWithBoundary := OPBPMNActivityModel new
		                           name: 'Receive With Timeout';
		                           type: OPBPMNNodeType Receive;
		                           yourself.
	boundaryTimer := OPBPMNBoundaryEventModel new
		                 name: 'Timeout';
		                 type: OPBPMNNodeType Timer;
		                 yourself.
	receiveTaskWithBoundary add: boundaryTimer.
	gwBoundary addFlow: (OPBPMNFlowModel from: gwBoundary to: receiveTaskWithBoundary).

	resultsMixed := OPBPMNGW04Eventbased validate: gwMixed inModel: model.
	resultsBoundary := OPBPMNGW04Eventbased validate: gwBoundary inModel: model.

	self assert: resultsMixed size equals: 1.
	self assert: resultsMixed first rule class identicalTo: OPBPMNGW04Eventbased.
	self assert: resultsMixed first objectReference identicalTo: gwMixed.
	self assert: resultsMixed first severity equals: 'Error'.
	self assert: resultsBoundary size equals: 1.
	self assert: resultsBoundary first rule class identicalTo: OPBPMNGW04Eventbased.
	self assert: resultsBoundary first objectReference identicalTo: gwBoundary.
	self assert: resultsBoundary first severity equals: 'Error'
]

{ #category : 'tests - gateways' }
OPBPMNValidationComprehensiveRulesTest >> testEventBasedGatewayWithoutOutgoingFlowsSkipsGW04 [

	| gateway results |
	gateway := OPBPMNGatewayModel new type: OPBPMNNodeType Eventbased.
	model add: gateway.

	results := controller validate: model.
	self
		deny:
		(results errors anySatisfy: [ :each | each objectReference == gateway and: [ each messageText includesSubstring: 'GW04' ] ])
		description: 'Event-based gateway with zero outgoing sequence flows must not trigger GW04'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testEventSubProcessAndNonInterruptingErrorStartEventInSubProcessValidation [

	| eventSubProcess validStart innerTask endEvent invalidSubProcess invalidErrorStart flow1 flow2 resultsValidSub resultsInvalidStart |
	eventSubProcess := OPBPMNSubProcessModel new name: 'SLA Monitor'.
	validStart := OPBPMNStartEventModel new
		              name: 'SLA Tick';
		              type: OPBPMNNodeType Timer;
		              isNonInterrupting: true;
		              yourself.
	innerTask := OPBPMNActivityModel new name: 'Notify'.
	endEvent := OPBPMNEndEventModel new name: 'Done'.
	flow1 := OPBPMNFlowModel from: validStart to: innerTask.
	flow2 := OPBPMNFlowModel from: innerTask to: endEvent.
	validStart addFlow: flow1.
	innerTask
		addFlow: flow1;
		addFlow: flow2.
	endEvent addFlow: flow2.
	eventSubProcess
		add: validStart;
		add: innerTask;
		add: endEvent.

	resultsValidSub := (OPBPMNAN01FlowNodeIncomingFlow validate: eventSubProcess inModel: model)
	                   , (OPBPMNAN02FlowNodeOutgoingFlow validate: eventSubProcess inModel: model).
	self assertEmpty: resultsValidSub.

	invalidSubProcess := OPBPMNSubProcessModel new name: 'Error Handler'.
	invalidErrorStart := OPBPMNStartEventModel new
		                     name: 'Invalid NI Error';
		                     type: OPBPMNNodeType Error;
		                     isNonInterrupting: true;
		                     yourself.
	invalidSubProcess add: invalidErrorStart.
	resultsInvalidStart := OPBPMNSE05Error validate: invalidErrorStart inModel: model.
	self assert: resultsInvalidStart size equals: 1.
	self assert: resultsInvalidStart first rule class identicalTo: OPBPMNSE05Error.
	self assert: resultsInvalidStart first objectReference identicalTo: invalidErrorStart.
	self assert: resultsInvalidStart first severity equals: 'Error'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testEventSubProcessWithNoneStartEventTriggersSE06Error [

	| eventSubProcess errorStart noneStart results |
	eventSubProcess := OPBPMNSubProcessModel new name: 'Event Handler'.
	errorStart := OPBPMNStartEventModel new
		              name: 'On Error';
		              type: OPBPMNNodeType Error;
		              yourself.
	noneStart := OPBPMNStartEventModel new name: 'Invalid None Start'.
	eventSubProcess
		add: errorStart;
		add: noneStart.
	model add: eventSubProcess.

	results := controller validate: model.
	self
		assert:
		(results errors anySatisfy: [ :each |
			 each objectReference == noneStart and: [ each messageText includesSubstring: 'SE06' ] ])
		description: 'None Start Event inside an Event Sub-Process must trigger SE06 error'
]

{ #category : 'tests - gateways' }
OPBPMNValidationComprehensiveRulesTest >> testExclusiveGatewayWithConditionalFlowTriggersGW06AndParallelSkipsGW06AndGW07 [

	| exclusiveGateway parallelGateway task1 task2 task3 condFlow normalFlow pFlow1 pFlow2 results |
	exclusiveGateway := OPBPMNGatewayModel new name: 'Decision'.
	parallelGateway := OPBPMNGatewayModel new type: OPBPMNNodeType Parallel.
	task1 := OPBPMNActivityModel new name: 'T1'.
	task2 := OPBPMNActivityModel new name: 'T2'.
	task3 := OPBPMNActivityModel new name: 'T3'.
	condFlow := OPBPMNFlowModel from: exclusiveGateway to: task1.
	condFlow
		type: 'Conditional';
		name: 'Cond'.
	normalFlow := OPBPMNFlowModel from: exclusiveGateway to: task2.
	normalFlow name: 'Other'.
	exclusiveGateway
		addFlow: condFlow;
		addFlow: normalFlow.
	task1 addFlow: condFlow.
	task2 addFlow: normalFlow.
	pFlow1 := OPBPMNFlowModel from: parallelGateway to: task2.
	pFlow2 := OPBPMNFlowModel from: parallelGateway to: task3.
	parallelGateway
		addFlow: pFlow1;
		addFlow: pFlow2.
	task2 addFlow: pFlow1.
	task3 addFlow: pFlow2.
	model
		add: exclusiveGateway;
		add: parallelGateway;
		add: task1;
		add: task2;
		add: task3.

	results := controller validate: model.
	self
		assert: (results errors anySatisfy: [ :each |
				 each objectReference == exclusiveGateway and: [ each messageText includesSubstring: 'GW06' ] ])
		description: 'Exclusive gateway with Conditional outgoing flow must trigger GW06 error'.
	self
		deny: (results errors anySatisfy: [ :each |
				 each objectReference == parallelGateway and: [ each messageText includesSubstring: 'GW06' ] ])
		description: 'Parallel gateway must be skipped by GW06'.
	self
		deny: (results warnings anySatisfy: [ :each |
				 each objectReference == parallelGateway and: [ each messageText includesSubstring: 'GW07' ] ])
		description: 'Parallel gateway must be skipped by GW07'
]

{ #category : 'tests - gateways' }
OPBPMNValidationComprehensiveRulesTest >> testExclusiveGatewayWithLabeledOutgoingFlowsDoesNotTriggerGW07 [

	| gateway target1 target2 flow1 flow2 results |
	gateway := OPBPMNGatewayModel new name: 'Decision'.
	gateway type: OPBPMNNodeType Exclusive.
	target1 := OPBPMNActivityModel new.
	target2 := OPBPMNActivityModel new.
	flow1 := (OPBPMNFlowModel from: gateway to: target1) name: 'Yes'.
	flow2 := (OPBPMNFlowModel from: gateway to: target2) name: 'No'.
	gateway
		addFlow: flow1;
		addFlow: flow2.
	results := OPBPMNGW07LabeledOutgoingFlows validate: gateway inModel: model.
	self assertEmpty: results
]

{ #category : 'tests - process' }
OPBPMNValidationComprehensiveRulesTest >> testExpandedSubProcessAndPoolsProcessValidationRules [

	| pool1 pool2 msgFlow startEvent endEvent emptySubProcess incompleteSubProcess innerTask flow1 flow2 resultsB2B resultsSubProcess emptyPoolModel emptyPoolResults |
	pool1 := OPBPMNPoolModel new name: 'Customer'.
	pool2 := OPBPMNPoolModel new name: 'Supplier'.
	msgFlow := (OPBPMNMessageFlowModel from: pool1 to: pool2)
		           name: 'Order';
		           yourself.
	pool1 addFlow: msgFlow.
	pool2 addFlow: msgFlow.
	model
		add: pool1;
		add: pool2.
	resultsB2B := OPBPMNPR2347ProcessErrors validate: model inModel: model.
	self assertEmpty: resultsB2B.

	emptyPoolModel := OPBPMNModel new.
	pool1 := OPBPMNPoolModel new name: 'Empty Pool'.
	emptyPoolModel add: pool1.
	emptyPoolResults := OPValidationResults new.
	emptyPoolResults addResults: (OPBPMNPR2347ProcessErrors validate: emptyPoolModel inModel: emptyPoolModel).
	self
		assert: (emptyPoolResults hasErrorsFor: pool1)
		description: 'Single unconfigured empty pool without message flows must attach PR02 error directly to the pool'.

	model := OPBPMNModel new.
	startEvent := OPBPMNStartEventModel new name: 'Start'.
	emptySubProcess := OPBPMNSubProcessModel new name: 'Empty Sub'.
	incompleteSubProcess := OPBPMNSubProcessModel new name: 'Incomplete Sub'.
	innerTask := OPBPMNActivityModel new name: 'Inner Task'.
	incompleteSubProcess add: innerTask.
	endEvent := OPBPMNEndEventModel new name: 'End'.
	flow1 := OPBPMNFlowModel from: startEvent to: emptySubProcess.
	flow2 := OPBPMNFlowModel from: emptySubProcess to: endEvent.
	startEvent addFlow: flow1.
	emptySubProcess
		addFlow: flow1;
		addFlow: flow2.
	endEvent addFlow: flow2.
	model
		add: startEvent;
		add: emptySubProcess;
		add: incompleteSubProcess;
		add: endEvent.

	resultsSubProcess := controller validate: model.
	self
		assert: (resultsSubProcess errors anySatisfy: [ :each |
				 each objectReference == emptySubProcess and: [ each messageText includesSubstring: 'PR02' ] ])
		description: 'Expanded subprocess without any inner activity must trigger PR02 error on the subprocess'.
	self
		assert: (resultsSubProcess warnings anySatisfy: [ :each |
				 each objectReference == incompleteSubProcess and: [ each messageText includesSubstring: 'PR07' ] ])
		description: 'Expanded subprocess without inner start and end events must trigger PR07 warning on the subprocess'
]

{ #category : 'tests - gateways' }
OPBPMNValidationComprehensiveRulesTest >> testGatewayBothMergingAndSplittingTriggersGW03Warning [

	| gateway in1 in2 out1 out2 f1 f2 f3 f4 results |
	gateway := OPBPMNGatewayModel new name: 'Mixed Gateway'.
	in1 := OPBPMNActivityModel new name: 'In 1'.
	in2 := OPBPMNActivityModel new name: 'In 2'.
	out1 := OPBPMNActivityModel new name: 'Out 1'.
	out2 := OPBPMNActivityModel new name: 'Out 2'.
	f1 := OPBPMNFlowModel from: in1 to: gateway.
	f2 := OPBPMNFlowModel from: in2 to: gateway.
	f3 := OPBPMNFlowModel from: gateway to: out1.
	f3 name: 'Yes'.
	f4 := OPBPMNFlowModel from: gateway to: out2.
	f4 name: 'No'.
	in1 addFlow: f1.
	gateway addFlow: f1.
	in2 addFlow: f2.
	gateway addFlow: f2.
	gateway addFlow: f3.
	out1 addFlow: f3.
	gateway addFlow: f4.
	out2 addFlow: f4.
	model
		add: in1;
		add: in2;
		add: gateway;
		add: out1;
		add: out2.

	results := controller validate: model.
	self
		assert:
		(results warnings anySatisfy: [ :each |
			 each objectReference == gateway and: [ each messageText includesSubstring: 'GW03' ] ])
		description: 'Gateway with multiple incoming and multiple outgoing flows must trigger GW03 warning'
]

{ #category : 'tests - gateways' }
OPBPMNValidationComprehensiveRulesTest >> testGatewayWithAssociationDoesNotAffectGW02 [

	| gateway inTask outTask inFlow outFlow annotation association results |
	gateway := OPBPMNGatewayModel new name: 'Gateway'.
	inTask := OPBPMNActivityModel new.
	outTask := OPBPMNActivityModel new.
	inFlow := OPBPMNFlowModel from: inTask to: gateway.
	outFlow := OPBPMNFlowModel from: gateway to: outTask.
	gateway
		addFlow: inFlow;
		addFlow: outFlow.
	annotation := OPBPMNAnnotationModel new text: 'Note'.
	association := OPBPMNAssociationModel new.
	association source: gateway.
	association target: annotation.
	gateway addAssociation: association.
	results := OPBPMNGW02Splitting validate: gateway inModel: model.
	self assert: results size equals: 1.
	self assert: results first rule class identicalTo: OPBPMNGW02Splitting.
	self assert: results first objectReference identicalTo: gateway.
	self assert: results first severity equals: 'Error'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testInterruptingTimerEventSubProcessDoesNotTriggerAN01OrAN02AndNormalSubProcessWithTypedStartTriggersSE06 [

	| eventSubProcess interruptingTimerStart innerTask endEvent f1 f2 normalSubProcess outerStart outerEnd invalidTypedStart fIn fOut resultsEventSub resultsNormalSub |
	eventSubProcess := OPBPMNSubProcessModel new name: 'Interrupting Timeout Handler'.
	interruptingTimerStart := OPBPMNStartEventModel new
		                          name: 'Timeout';
		                          type: OPBPMNNodeType Timer;
		                          isNonInterrupting: false;
		                          yourself.
	innerTask := OPBPMNActivityModel new name: 'Abort Order'.
	endEvent := OPBPMNEndEventModel new name: 'Aborted'.
	f1 := OPBPMNFlowModel from: interruptingTimerStart to: innerTask.
	f2 := OPBPMNFlowModel from: innerTask to: endEvent.
	interruptingTimerStart addFlow: f1.
	innerTask
		addFlow: f1;
		addFlow: f2.
	endEvent addFlow: f2.
	eventSubProcess
		add: interruptingTimerStart;
		add: innerTask;
		add: endEvent.
	model add: eventSubProcess.

	resultsEventSub := (OPBPMNAN01FlowNodeIncomingFlow validate: eventSubProcess inModel: model)
	                   , (OPBPMNAN02FlowNodeOutgoingFlow validate: eventSubProcess inModel: model).
	self assertEmpty: resultsEventSub.

	outerStart := OPBPMNStartEventModel new name: 'Start'.
	normalSubProcess := OPBPMNSubProcessModel new name: 'Embedded SubProcess'.
	invalidTypedStart := OPBPMNStartEventModel new
		                     name: 'Invalid Timer In Embedded Sub';
		                     type: OPBPMNNodeType Timer;
		                     yourself.
	outerEnd := OPBPMNEndEventModel new name: 'End'.
	fIn := OPBPMNFlowModel from: outerStart to: normalSubProcess.
	fOut := OPBPMNFlowModel from: normalSubProcess to: outerEnd.
	outerStart addFlow: fIn.
	normalSubProcess
		addFlow: fIn;
		addFlow: fOut.
	outerEnd addFlow: fOut.
	normalSubProcess add: invalidTypedStart.
	model
		add: outerStart;
		add: normalSubProcess;
		add: outerEnd.

	resultsNormalSub := controller validate: model.
	self
		assert: (resultsNormalSub errors anySatisfy: [ :each |
				 each objectReference == invalidTypedStart and: [ each messageText includesSubstring: 'SE06' ] ])
		description: 'Typed Start Event inside a normal Embedded Sub-Process (connected to sequence flows) must trigger SE06 error'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testLinkEventWithEmptyOrNilNameTriggersIE05AndScopesWorkAcrossPoolLaneSubProcessAndDetached [

	| nilLink blankThrow pool lane laneThrow laneCatch subProcess subThrow subCatch detachedThrow results detachedResults |
	nilLink := OPBPMNIntermediateEventModel new
		           name: nil;
		           type: OPBPMNNodeType Link;
		           yourself.
	blankThrow := OPBPMNIntermediateEventModel new
		              name: '   ';
		              type: OPBPMNNodeType LinkThrow;
		              yourself.
	pool := OPBPMNPoolModel new name: 'Pool Scope'.
	lane := OPBPMNLaneModel new name: 'Lane 1'.
	laneThrow := OPBPMNIntermediateEventModel new
		             name: 'L1';
		             type: OPBPMNNodeType LinkThrow;
		             yourself.
	laneCatch := OPBPMNIntermediateEventModel new
		             name: 'L1';
		             type: OPBPMNNodeType Link;
		             yourself.
	lane
		add: laneThrow;
		add: laneCatch.
	pool add: lane.
	subProcess := OPBPMNSubProcessModel new name: 'Sub Scope'.
	subThrow := OPBPMNIntermediateEventModel new
		            name: 'S1';
		            type: OPBPMNNodeType LinkThrow;
		            yourself.
	subCatch := OPBPMNIntermediateEventModel new
		            name: 'S1';
		            type: OPBPMNNodeType Link;
		            yourself.
	subProcess
		add: subThrow;
		add: subCatch.
	model
		add: nilLink;
		add: blankThrow;
		add: pool;
		add: subProcess.

	results := controller validate: model.
	self
		assert:
		(results errors anySatisfy: [ :each | each objectReference == nilLink and: [ each messageText includesSubstring: 'IE05' ] ])
		description: 'Link event with nil name must trigger IE05 error'.
	self
		assert: (results errors anySatisfy: [ :each |
				 each objectReference == blankThrow and: [ each messageText includesSubstring: 'IE05' ] ])
		description: 'Link event with whitespace name must trigger IE05 error'.
	self
		deny: (results errors anySatisfy: [ :each |
					 ({
						  laneThrow.
						  laneCatch.
						  subThrow.
						  subCatch } includes: each objectReference) and: [ each messageText includesSubstring: 'IE05' ] ])
		description: 'Properly paired Link events inside Pool/Lane and SubProcess scopes must pass IE05'.

	detachedThrow := OPBPMNIntermediateEventModel new
		                 name: 'Orphan';
		                 type: OPBPMNNodeType LinkThrow;
		                 yourself.
	detachedResults := OPBPMNIE05LinkEventPairing validate: detachedThrow inModel: model.
	self
		assert: (detachedResults anySatisfy: [ :each | each messageText includesSubstring: 'IE05' ])
		description: 'Detached LinkThrow without owner must trigger IE05 error'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testLinkEventsPairingValidationRuleIE05 [
	| throwLinkA catchLinkA orphanThrow duplicateCatch1 duplicateCatch2 throwDuplicate results |
	throwLinkA := OPBPMNIntermediateEventModel new
		name: 'GoToSectionA';
		type: OPBPMNNodeType LinkThrow;
		yourself.
	catchLinkA := OPBPMNIntermediateEventModel new
		name: 'GoToSectionA';
		type: OPBPMNNodeType Link;
		yourself.
	orphanThrow := OPBPMNIntermediateEventModel new
		name: 'MissingTarget';
		type: OPBPMNNodeType LinkThrow;
		yourself.
	throwDuplicate := OPBPMNIntermediateEventModel new
		name: 'AmbiguousLink';
		type: OPBPMNNodeType LinkThrow;
		yourself.
	duplicateCatch1 := OPBPMNIntermediateEventModel new
		name: 'AmbiguousLink';
		type: OPBPMNNodeType Link;
		yourself.
	duplicateCatch2 := OPBPMNIntermediateEventModel new
		name: 'AmbiguousLink';
		type: OPBPMNNodeType Link;
		yourself.
	model
		add: throwLinkA;
		add: catchLinkA;
		add: orphanThrow;
		add: throwDuplicate;
		add: duplicateCatch1;
		add: duplicateCatch2.

	results := controller validate: model.
	self
		deny: (results errors anySatisfy: [ :each |
			(each objectReference == throwLinkA or: [ each objectReference == catchLinkA ])
				and: [ each messageText includesSubstring: 'IE05' ] ])
		description: 'Properly paired LinkThrow and Link catch events must not trigger IE05 error'.
	self
		assert: (results errors anySatisfy: [ :each |
			each objectReference == orphanThrow and: [ each messageText includesSubstring: 'IE05' ] ])
		description: 'Unpaired LinkThrow event must trigger IE05 error'.
	self
		assert: (results errors anySatisfy: [ :each |
			each objectReference == throwDuplicate and: [ each messageText includesSubstring: 'IE05' ] ])
		description: 'LinkThrow event with multiple matching Link catch events in the same scope must trigger IE05 error'
]

{ #category : 'tests - activities' }
OPBPMNValidationComprehensiveRulesTest >> testManualTaskCanHaveIncomingAndOutgoingMessageFlowsWithoutAC03OrAC04Error [

	| manualTask blackBoxPool inMsg outMsg results |
	manualTask := OPBPMNActivityModel new
		              name: 'Hand Over Signed Contract';
		              type: OPBPMNNodeType Manual;
		              yourself.
	blackBoxPool := OPBPMNPoolModel new name: 'Client'.
	inMsg := (OPBPMNMessageFlowModel from: blackBoxPool to: manualTask) name: 'Signed Copy'.
	outMsg := (OPBPMNMessageFlowModel from: manualTask to: blackBoxPool) name: 'Receipt'.
	manualTask
		addFlow: inMsg;
		addFlow: outMsg.

	results := (OPBPMNAC03MessageReceiveOther validate: manualTask inModel: model)
	           , (OPBPMNAC04MessageSendOther validate: manualTask inModel: model).
	self assertEmpty: results
]

{ #category : 'tests - gateways' }
OPBPMNValidationComprehensiveRulesTest >> testMergingExclusiveGatewayAndEventBasedGatewayDoNotTriggerAN05Warning [

	| mergingExclusiveGateway eventBasedGateway in1 in2 out1 catch1 catch2 resultsMerging resultsEventBased |
	mergingExclusiveGateway := OPBPMNGatewayModel new
		                           name: '';
		                           type: OPBPMNNodeType Exclusive;
		                           yourself.
	in1 := OPBPMNActivityModel new name: 'In 1'.
	in2 := OPBPMNActivityModel new name: 'In 2'.
	out1 := OPBPMNActivityModel new name: 'Out 1'.
	mergingExclusiveGateway
		addFlow: (OPBPMNFlowModel from: in1 to: mergingExclusiveGateway);
		addFlow: (OPBPMNFlowModel from: in2 to: mergingExclusiveGateway);
		addFlow: (OPBPMNFlowModel from: mergingExclusiveGateway to: out1).

	eventBasedGateway := OPBPMNGatewayModel new
		                     name: '';
		                     type: OPBPMNNodeType Eventbased;
		                     yourself.
	catch1 := OPBPMNIntermediateEventModel new
		          name: 'C1';
		          type: OPBPMNNodeType Timer;
		          yourself.
	catch2 := OPBPMNIntermediateEventModel new
		          name: 'C2';
		          type: OPBPMNNodeType Receive;
		          yourself.
	eventBasedGateway
		addFlow: (OPBPMNFlowModel from: out1 to: eventBasedGateway);
		addFlow: (OPBPMNFlowModel from: eventBasedGateway to: catch1);
		addFlow: (OPBPMNFlowModel from: eventBasedGateway to: catch2).

	resultsMerging := OPBPMNAN05LabelValidation validate: mergingExclusiveGateway inModel: model.
	resultsEventBased := OPBPMNAN05LabelValidation validate: eventBasedGateway inModel: model.
	self assertEmpty: resultsMerging.
	self assertEmpty: resultsEventBased
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testMessageEndEventWithAssociationStillTriggersEE03WhenMissingMessageFlow [

	| endEvent annotation association results |
	endEvent := OPBPMNEndEventModel new name: 'Message End'.
	endEvent type: OPBPMNNodeType Send.
	annotation := OPBPMNAnnotationModel new text: 'Note'.
	association := OPBPMNAssociationModel new.
	association source: endEvent.
	association target: annotation.
	endEvent addAssociation: association.
	results := OPBPMNEE03MessageSend validate: endEvent inModel: model.
	self assert: results size equals: 1.
	self assert: results first rule class identicalTo: OPBPMNEE03MessageSend.
	self assert: results first objectReference identicalTo: endEvent.
	self assert: results first severity equals: 'Warning'
]

{ #category : 'tests - activities' }
OPBPMNValidationComprehensiveRulesTest >> testMessageFlowWithWhitespaceOrNilNameTriggersAN04Warning [

	| sendTask pool msgFlowWhitespace results |
	sendTask := OPBPMNActivityModel new
		            name: 'Send Task';
		            type: OPBPMNNodeType Send;
		            yourself.
	pool := OPBPMNPoolModel new name: 'Partner'.
	msgFlowWhitespace := (OPBPMNMessageFlowModel from: sendTask to: pool)
		                     name: '   ';
		                     yourself.
	sendTask addFlow: msgFlowWhitespace.
	results := OPBPMNAN04LabeledMessageFlow validate: sendTask inModel: model.
	self assert: results size equals: 1.
	self assert: results first rule class identicalTo: OPBPMNAN04LabeledMessageFlow.
	self assert: results first objectReference identicalTo: sendTask.
	self assert: results first severity equals: 'Warning'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testMessageStartEventWithAssociationStillTriggersSE03WhenMissingMessageFlow [

	| startEvent annotation association results |
	startEvent := OPBPMNStartEventModel new name: 'Message Start'.
	startEvent type: OPBPMNNodeType Receive.
	annotation := OPBPMNAnnotationModel new text: 'Note'.
	association := OPBPMNAssociationModel new.
	association source: annotation.
	association target: startEvent.
	startEvent addAssociation: association.
	results := OPBPMNSE03MessageReceive validate: startEvent inModel: model.
	self assert: results size equals: 1.
	self assert: results first rule class identicalTo: OPBPMNSE03MessageReceive.
	self assert: results first objectReference identicalTo: startEvent.
	self assert: results first severity equals: 'Warning'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testMultipleThrowAndParallelMultipleEventsMessageFlowValidationRules [

	| pool multipleThrowIE multipleCatchIE parallelMultipleIE parallelMultipleSE resultsThrowValid resultsCatchInvalid resultsParallelIE resultsParallelSE |
	pool := OPBPMNPoolModel new name: 'External'.
	multipleThrowIE := OPBPMNIntermediateEventModel new
		                   name: 'Throw Mult';
		                   type: OPBPMNNodeType MultipleThrow;
		                   yourself.
	multipleThrowIE addFlow: (OPBPMNMessageFlowModel from: multipleThrowIE to: pool).

	multipleCatchIE := OPBPMNIntermediateEventModel new
		                   name: 'Catch Mult';
		                   type: OPBPMNNodeType Multiple;
		                   yourself.
	multipleCatchIE addFlow: (OPBPMNMessageFlowModel from: multipleCatchIE to: pool).

	parallelMultipleIE := OPBPMNIntermediateEventModel new
		                      name: 'Catch ParMult';
		                      type: OPBPMNNodeType ParallelMultiple;
		                      yourself.
	parallelMultipleIE addFlow: (OPBPMNMessageFlowModel from: pool to: parallelMultipleIE).

	parallelMultipleSE := OPBPMNStartEventModel new
		                      name: 'Start ParMult';
		                      type: OPBPMNNodeType ParallelMultiple;
		                      yourself.
	parallelMultipleSE addFlow: (OPBPMNMessageFlowModel from: pool to: parallelMultipleSE).

	resultsThrowValid := OPBPMNIE04MessageSendOther validate: multipleThrowIE inModel: model.
	resultsCatchInvalid := OPBPMNIE04MessageSendOther validate: multipleCatchIE inModel: model.
	resultsParallelIE := OPBPMNIE03MessageReceiveOther validate: parallelMultipleIE inModel: model.
	resultsParallelSE := OPBPMNSE04MessageOther validate: parallelMultipleSE inModel: model.

	self assertEmpty: resultsThrowValid.
	self assert: resultsCatchInvalid size equals: 1.
	self assert: resultsCatchInvalid first rule class identicalTo: OPBPMNIE04MessageSendOther.
	self assert: resultsCatchInvalid first objectReference identicalTo: multipleCatchIE.
	self assert: resultsCatchInvalid first severity equals: 'Error'.
	self assertEmpty: resultsParallelIE.
	self assertEmpty: resultsParallelSE
]

{ #category : 'tests - activities' }
OPBPMNValidationComprehensiveRulesTest >> testNodeWithMultipleConditionalFlowsAndNoDefaultFlowTriggersAN06Error [

	| task target1 target2 condFlow1 condFlow2 results |
	task := OPBPMNActivityModel new name: 'Task'.
	target1 := OPBPMNActivityModel new name: 'T1'.
	target2 := OPBPMNActivityModel new name: 'T2'.
	condFlow1 := (OPBPMNFlowModel from: task to: target1)
		             type: 'Conditional';
		             yourself.
	condFlow2 := (OPBPMNFlowModel from: task to: target2)
		             type: 'Conditional';
		             yourself.
	task
		addFlow: condFlow1;
		addFlow: condFlow2.
	results := OPBPMNAN06OnlyConditionalFlow validate: task inModel: model.
	self assert: results size equals: 1.
	self assert: results first rule class identicalTo: OPBPMNAN06OnlyConditionalFlow.
	self assert: results first objectReference identicalTo: task.
	self assert: results first severity equals: 'Error'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testNonInterruptingCancelOrCompensationBoundaryEventTriggersBE05Error [

	| cancelBoundary compBoundary cancelResults compResults |
	cancelBoundary := OPBPMNBoundaryEventModel new
		                  name: 'Cancel';
		                  type: OPBPMNNodeType Cancel;
		                  isNonInterrupting: true;
		                  yourself.
	compBoundary := OPBPMNBoundaryEventModel new
		                name: 'Comp';
		                type: OPBPMNNodeType CatchCompensation;
		                isNonInterrupting: true;
		                yourself.
	cancelResults := OPBPMNBE05ErrorNonInterrupting validate: cancelBoundary inModel: model.
	compResults := OPBPMNBE05ErrorNonInterrupting validate: compBoundary inModel: model.
	self assert: cancelResults size equals: 1.
	self assert: cancelResults first rule class identicalTo: OPBPMNBE05ErrorNonInterrupting.
	self assert: cancelResults first objectReference identicalTo: cancelBoundary.
	self assert: cancelResults first severity equals: 'Error'.
	self assert: compResults size equals: 1.
	self assert: compResults first rule class identicalTo: OPBPMNBE05ErrorNonInterrupting.
	self assert: compResults first objectReference identicalTo: compBoundary.
	self assert: compResults first severity equals: 'Error'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testNonInterruptingTimerBoundaryEventPassesBE05 [

	| task timerBoundary targetTask flow results |
	task := OPBPMNActivityModel new name: 'Work'.
	targetTask := OPBPMNActivityModel new name: 'Reminder'.
	timerBoundary := OPBPMNBoundaryEventModel new
		                 name: 'Every Hour';
		                 type: OPBPMNNodeType Timer;
		                 isNonInterrupting: true;
		                 yourself.
	task add: timerBoundary.
	flow := OPBPMNFlowModel from: timerBoundary to: targetTask.
	timerBoundary addFlow: flow.
	targetTask addFlow: flow.
	model
		add: task;
		add: targetTask.

	results := controller validate: model.
	self
		deny: (results errors anySatisfy: [ :each | each messageText includesSubstring: 'BE05' ])
		description: 'Non-interrupting Timer boundary event must not trigger BE05'
]

{ #category : 'tests - process' }
OPBPMNValidationComprehensiveRulesTest >> testPR04AllInsidePoolTriggeredWhenActivityIsOutsidePool [
	| pool taskInPool taskOutside results |
	pool := OPBPMNPoolModel new name: 'Pool'.
	taskInPool := OPBPMNActivityModel new name: 'Task In Pool'.
	pool add: taskInPool.
	taskOutside := OPBPMNActivityModel new name: 'Task Outside'.
	model add: pool; add: taskOutside.
	results := controller validate: model.
	self
		assert: (results warnings anySatisfy: [ :each | each messageText includesSubstring: 'PR04' ])
		description: 'Activity outside pool when pool is present must produce PR04 warning'
]

{ #category : 'tests - process' }
OPBPMNValidationComprehensiveRulesTest >> testPR04TriggeredWhenStartEventOrDataObjectIsOutsidePool [
	| pool startInPool taskInPool endInPool orphanDataObject results |
	pool := OPBPMNPoolModel new name: 'Main Pool'.
	startInPool := OPBPMNStartEventModel new name: 'Start'.
	taskInPool := OPBPMNActivityModel new name: 'Task'.
	endInPool := OPBPMNEndEventModel new name: 'End'.
	pool add: startInPool; add: taskInPool; add: endInPool.
	orphanDataObject := OPBPMNDataObjectModel new name: 'Orphan Data'.
	model add: pool; add: orphanDataObject.
	results := controller validate: model.
	self
		assert: (results warnings anySatisfy: [ :each | each messageText includesSubstring: 'PR04' ])
		description: 'Data object or flow node outside pool when pool is present must trigger PR04 warning'
]

{ #category : 'tests - process' }
OPBPMNValidationComprehensiveRulesTest >> testPR07WarnsWhenProcessMissingEndEvent [
	| startEvent task results |
	startEvent := OPBPMNStartEventModel new name: 'Start'.
	task := OPBPMNActivityModel new name: 'Task'.
	model add: startEvent; add: task.
	results := controller validate: model.
	self
		assert: (results warnings anySatisfy: [ :each | each messageText includesSubstring: 'PR07' ])
		description: 'Process without end event must trigger PR07 warning'
]

{ #category : 'tests - gateways' }
OPBPMNValidationComprehensiveRulesTest >> testParallelAndEventBasedGatewayAllowLabeledNormalOutgoingFlowsInGW05 [

	| parallelGateway target1 target2 flow1 flow2 results |
	parallelGateway := OPBPMNGatewayModel new
		                   name: 'Parallel Split';
		                   type: OPBPMNNodeType Parallel;
		                   yourself.
	target1 := OPBPMNActivityModel new name: 'Branch A'.
	target2 := OPBPMNActivityModel new name: 'Branch B'.
	flow1 := (OPBPMNFlowModel from: parallelGateway to: target1)
		         name: 'Track 1';
		         type: 'Normal';
		         yourself.
	flow2 := (OPBPMNFlowModel from: parallelGateway to: target2)
		         name: 'Track 2';
		         type: 'Normal';
		         yourself.
	parallelGateway
		addFlow: flow1;
		addFlow: flow2.

	results := OPBPMNGW05ParallelEventGatewayOutgoingFlows validate: parallelGateway inModel: model.
	self assertEmpty: results
]

{ #category : 'tests - gateways' }
OPBPMNValidationComprehensiveRulesTest >> testParallelGatewayWithDefaultOutgoingFlowTriggersGW05AndNilNameDoesNotTriggerGW05 [

	| parallelWithNilName parallelWithDefault t1 t2 flowNil1 flowNil2 flowDefault flowNormal resultsNilName resultsDefault |
	parallelWithNilName := OPBPMNGatewayModel new
		                       name: 'Parallel Clean';
		                       type: OPBPMNNodeType Parallel;
		                       yourself.
	t1 := OPBPMNActivityModel new name: 'T1'.
	t2 := OPBPMNActivityModel new name: 'T2'.
	flowNil1 := (OPBPMNFlowModel from: parallelWithNilName to: t1)
		            name: nil;
		            yourself.
	flowNil2 := (OPBPMNFlowModel from: parallelWithNilName to: t2)
		            name: '';
		            yourself.
	parallelWithNilName
		addFlow: flowNil1;
		addFlow: flowNil2.

	parallelWithDefault := OPBPMNGatewayModel new
		                       name: 'Parallel Default';
		                       type: OPBPMNNodeType Parallel;
		                       yourself.
	flowDefault := (OPBPMNFlowModel from: parallelWithDefault to: t1)
		               type: 'Default';
		               yourself.
	flowNormal := (OPBPMNFlowModel from: parallelWithDefault to: t2)
		              type: 'Normal';
		              yourself.
	parallelWithDefault
		addFlow: flowDefault;
		addFlow: flowNormal.

	resultsNilName := OPBPMNGW05ParallelEventGatewayOutgoingFlows validate: parallelWithNilName inModel: model.
	resultsDefault := OPBPMNGW05ParallelEventGatewayOutgoingFlows validate: parallelWithDefault inModel: model.
	self assertEmpty: resultsNilName.
	self assert: resultsDefault size equals: 1.
	self assert: resultsDefault first rule class identicalTo: OPBPMNGW05ParallelEventGatewayOutgoingFlows.
	self assert: resultsDefault first objectReference identicalTo: parallelWithDefault.
	self assert: resultsDefault first severity equals: 'Error'
]

{ #category : 'tests - process' }
OPBPMNValidationComprehensiveRulesTest >> testPoolMissingTopLevelStartAndEndEventsTriggersPR07EvenWhenSubProcessHasThem [
	| pool subProcess innerStart innerTask innerEnd results |
	pool := OPBPMNPoolModel new name: 'Main Pool'.
	subProcess := OPBPMNSubProcessModel new name: 'SubProcess'.
	innerStart := OPBPMNStartEventModel new name: 'Inner Start'.
	innerTask := OPBPMNActivityModel new name: 'Inner Task'.
	innerEnd := OPBPMNEndEventModel new name: 'Inner End'.
	subProcess add: innerStart; add: innerTask; add: innerEnd.
	pool add: subProcess.
	model add: pool.
	results := controller validate: model.
	self
		assert: (results warnings anySatisfy: [ :each | each messageText includesSubstring: 'PR07' ])
		description: 'Pool without top-level start and end events must trigger PR07 even if an inner subprocess has start and end events'
]

{ #category : 'tests - activities' }
OPBPMNValidationComprehensiveRulesTest >> testReceiveAndSendActivitiesWithMessageFlowsPassAC01AndAC02 [

	| pool1 pool2 receiveTask sendTask sendEvent incomingMessage outgoingMessage eventMessage results |
	pool1 := OPBPMNPoolModel new name: 'Pool 1'.
	pool2 := OPBPMNPoolModel new name: 'Pool 2'.
	receiveTask := OPBPMNActivityModel new
		               name: 'Receive Order';
		               type: OPBPMNNodeType Receive;
		               yourself.
	sendTask := OPBPMNActivityModel new
		            name: 'Send Invoice';
		            type: OPBPMNNodeType Send;
		            yourself.
	sendEvent := OPBPMNIntermediateEventModel new
		             name: 'Notify Partner';
		             type: OPBPMNNodeType Send;
		             yourself.
	pool1
		add: receiveTask;
		add: sendTask;
		add: sendEvent.
	incomingMessage := OPBPMNMessageFlowModel from: pool2 to: receiveTask.
	incomingMessage name: 'Order'.
	pool2 addFlow: incomingMessage.
	receiveTask addFlow: incomingMessage.
	outgoingMessage := OPBPMNMessageFlowModel from: sendTask to: pool2.
	outgoingMessage name: 'Invoice'.
	sendTask addFlow: outgoingMessage.
	pool2 addFlow: outgoingMessage.
	eventMessage := OPBPMNMessageFlowModel from: sendEvent to: pool2.
	eventMessage name: 'Notification'.
	sendEvent addFlow: eventMessage.
	pool2 addFlow: eventMessage.
	model
		add: pool1;
		add: pool2.

	results := controller validate: model.
	self
		deny: (results warnings anySatisfy: [ :each | each messageText includesSubstring: 'AC01' ])
		description: 'Receive task with incoming Message Flow must not trigger AC01'.
	self
		deny: (results warnings anySatisfy: [ :each | each messageText includesSubstring: 'AC02' ])
		description: 'Send task with outgoing Message Flow must not trigger AC02'.
	self
		deny: (results warnings anySatisfy: [ :each | each messageText includesSubstring: 'IE02' ])
		description: 'Send intermediate event with outgoing Message Flow must not trigger IE02'
]

{ #category : 'tests - activities' }
OPBPMNValidationComprehensiveRulesTest >> testServiceAndUserTasksCanHaveIncomingAndOutgoingMessageFlowsWithoutAC03OrAC04Error [

	| serviceTask userTask blackBoxPool inMsg1 outMsg1 inMsg2 outMsg2 results |
	serviceTask := OPBPMNActivityModel new
		               name: 'Service Task';
		               type: OPBPMNNodeType Service;
		               yourself.
	userTask := OPBPMNActivityModel new
		            name: 'User Task';
		            type: OPBPMNNodeType User;
		            yourself.
	blackBoxPool := OPBPMNPoolModel new name: 'External Partner'.
	inMsg1 := (OPBPMNMessageFlowModel from: blackBoxPool to: serviceTask) name: 'Req 1'.
	outMsg1 := (OPBPMNMessageFlowModel from: serviceTask to: blackBoxPool) name: 'Resp 1'.
	serviceTask
		addFlow: inMsg1;
		addFlow: outMsg1.
	inMsg2 := (OPBPMNMessageFlowModel from: blackBoxPool to: userTask) name: 'Req 2'.
	outMsg2 := (OPBPMNMessageFlowModel from: userTask to: blackBoxPool) name: 'Resp 2'.
	userTask
		addFlow: inMsg2;
		addFlow: outMsg2.

	results := (OPBPMNAC03MessageReceiveOther validate: serviceTask inModel: model)
	           , (OPBPMNAC04MessageSendOther validate: serviceTask inModel: model)
	           , (OPBPMNAC03MessageReceiveOther validate: userTask inModel: model)
	           , (OPBPMNAC04MessageSendOther validate: userTask inModel: model).
	self assertEmpty: results
]

{ #category : 'tests - gateways' }
OPBPMNValidationComprehensiveRulesTest >> testSplittingExclusiveGatewayWithUnlabeledFlowTriggersGW07Warning [

	| gateway task1 task2 labeledFlow unlabeledFlow results |
	gateway := OPBPMNGatewayModel new name: 'Check?'.
	task1 := OPBPMNActivityModel new name: 'A'.
	task2 := OPBPMNActivityModel new name: 'B'.
	labeledFlow := OPBPMNFlowModel from: gateway to: task1.
	labeledFlow name: 'Yes'.
	unlabeledFlow := OPBPMNFlowModel from: gateway to: task2.
	gateway
		addFlow: labeledFlow;
		addFlow: unlabeledFlow.
	task1 addFlow: labeledFlow.
	task2 addFlow: unlabeledFlow.
	model
		add: gateway;
		add: task1;
		add: task2.

	results := controller validate: model.
	self
		assert:
		(results warnings anySatisfy: [ :each |
			 each objectReference == gateway and: [ each messageText includesSubstring: 'GW07' ] ])
		description: 'Splitting exclusive gateway with unlabeled non-Default outgoing flow must trigger GW07 warning'
]

{ #category : 'tests - activities' }
OPBPMNValidationComprehensiveRulesTest >> testStartEventOrParallelGatewayCannotHaveDefaultOutgoingSequenceFlow [

	| startEvent parallelGateway target1 target2 startDefaultFlow startNormalFlow gwDefaultFlow gwNormalFlow startResults gwResults |
	startEvent := OPBPMNStartEventModel new name: 'Start'.
	parallelGateway := OPBPMNGatewayModel new
		                   name: 'Parallel Split';
		                   type: OPBPMNNodeType Parallel;
		                   yourself.
	target1 := OPBPMNActivityModel new name: 'T1'.
	target2 := OPBPMNActivityModel new name: 'T2'.
	startDefaultFlow := (OPBPMNFlowModel from: startEvent to: target1)
		                    type: 'Default';
		                    yourself.
	startNormalFlow := (OPBPMNFlowModel from: startEvent to: target2)
		                   type: 'Normal';
		                   yourself.
	startEvent
		addFlow: startDefaultFlow;
		addFlow: startNormalFlow.

	gwDefaultFlow := (OPBPMNFlowModel from: parallelGateway to: target1)
		                 type: 'Default';
		                 yourself.
	gwNormalFlow := (OPBPMNFlowModel from: parallelGateway to: target2)
		                type: 'Normal';
		                yourself.
	parallelGateway
		addFlow: gwDefaultFlow;
		addFlow: gwNormalFlow.

	startResults := OPBPMNAN03MaxOneDefaultFlow validate: startEvent inModel: model.
	gwResults := OPBPMNAN03MaxOneDefaultFlow validate: parallelGateway inModel: model.
	self assert: startResults size equals: 1.
	self assert: startResults first rule class identicalTo: OPBPMNAN03MaxOneDefaultFlow.
	self assert: startResults first objectReference identicalTo: startEvent.
	self assert: startResults first severity equals: 'Error'.
	self assert: gwResults size equals: 1.
	self assert: gwResults first rule class identicalTo: OPBPMNAN03MaxOneDefaultFlow.
	self assert: gwResults first objectReference identicalTo: parallelGateway.
	self assert: gwResults first severity equals: 'Error'
]

{ #category : 'tests - events' }
OPBPMNValidationComprehensiveRulesTest >> testStartEventWithAssociationDoesNotTriggerSE04 [

	| startEvent annotation association results |
	startEvent := OPBPMNStartEventModel new name: 'Start'.
	startEvent type: OPBPMNNodeType None.
	annotation := OPBPMNAnnotationModel new text: 'Note'.
	association := OPBPMNAssociationModel new.
	association source: annotation.
	association target: startEvent.
	startEvent addAssociation: association.
	results := OPBPMNSE04MessageOther validate: startEvent inModel: model.
	self assertEmpty: results
]

{ #category : 'tests - activities' }
OPBPMNValidationComprehensiveRulesTest >> testSubProcessWithMultipleIncomingOrOutgoingSequenceFlowsTriggersAC05Warning [

	| subProcess collapsedSubProcess s1 s2 t1 t2 resultsSub resultsCollapsed |
	subProcess := OPBPMNSubProcessModel new name: 'Expanded SubProcess'.
	collapsedSubProcess := OPBPMNCollapsedSubProcessModel new name: 'Collapsed SubProcess'.
	s1 := OPBPMNStartEventModel new.
	s2 := OPBPMNStartEventModel new.
	t1 := OPBPMNEndEventModel new.
	t2 := OPBPMNEndEventModel new.
	subProcess
		addFlow: (OPBPMNFlowModel from: s1 to: subProcess);
		addFlow: (OPBPMNFlowModel from: s2 to: subProcess).
	collapsedSubProcess
		addFlow: (OPBPMNFlowModel from: collapsedSubProcess to: t1);
		addFlow: (OPBPMNFlowModel from: collapsedSubProcess to: t2).

	resultsSub := OPBPMNAC05ActivityMergingFlows validate: subProcess inModel: model.
	resultsCollapsed := OPBPMNAC05ActivityMergingFlows validate: collapsedSubProcess inModel: model.
	self assert: resultsSub size equals: 1.
	self assert: resultsSub first rule class identicalTo: OPBPMNAC05ActivityMergingFlows.
	self assert: resultsSub first objectReference identicalTo: subProcess.
	self assert: resultsSub first severity equals: 'Warning'.
	self assert: resultsCollapsed size equals: 1.
	self assert: resultsCollapsed first rule class identicalTo: OPBPMNAC05ActivityMergingFlows.
	self assert: resultsCollapsed first objectReference identicalTo: collapsedSubProcess.
	self assert: resultsCollapsed first severity equals: 'Warning'
]

{ #category : 'tests - activities' }
OPBPMNValidationComprehensiveRulesTest >> testUnconnectedDataObjectAndAnnotationTriggerAN07Warning [
	| connectedData unconnectedData connectedAnnotation unconnectedAnnotation task dataFlow assoc results |
	task := OPBPMNActivityModel new name: 'Process Task'.
	connectedData := OPBPMNDataObjectModel new name: 'Connected Data'.
	unconnectedData := OPBPMNDataObjectModel new name: 'Orphan Data'.
	connectedAnnotation := OPBPMNAnnotationModel new text: 'Connected Note'.
	unconnectedAnnotation := OPBPMNAnnotationModel new text: 'Orphan Note'.
	dataFlow := OPBPMNDataFlowModel from: connectedData to: task.
	connectedData addFlow: dataFlow.
	task addFlow: dataFlow.
	assoc := OPBPMNAssociationModel new
		source: connectedAnnotation;
		target: task;
		yourself.
	connectedAnnotation addAssociation: assoc.
	task addAssociation: assoc.
	model
		add: task;
		add: connectedData;
		add: unconnectedData;
		add: connectedAnnotation;
		add: unconnectedAnnotation.

	results := controller validate: model.
	self
		deny: (results warnings anySatisfy: [ :each |
			(each objectReference == connectedData or: [ each objectReference == connectedAnnotation ])
				and: [ each messageText includesSubstring: 'AN07' ] ])
		description: 'Connected DataObject and Annotation must not trigger AN07 warning'.
	self
		assert: (results warnings anySatisfy: [ :each |
			each objectReference == unconnectedData and: [ each messageText includesSubstring: 'AN07' ] ])
		description: 'Unconnected DataObject must trigger AN07 warning'.
	self
		assert: (results warnings anySatisfy: [ :each |
			each objectReference == unconnectedAnnotation and: [ each messageText includesSubstring: 'AN07' ] ])
		description: 'Unconnected Annotation must trigger AN07 warning'
]

{ #category : 'tests - ui' }
OPBPMNValidationComprehensiveRulesTest >> testValidationSessionHighlightModelAndFlowAndTaskRestoresLosslessly [

	| project projectController diagramController task1 task2 flow session task1Shape theme |
	project := OPProject new.
	project addModel: model.
	projectController := OPProjectController forProject: project.
	diagramController := OPBPMNDiagramController new.
	projectController addDiagramController: diagramController.
	diagramController
		canvasPresenter: (OPCanvasPresenter new
				 canvas: RSCanvas new;
				 yourself);
		diagramElement: (OPOpenPonkDiagram forModelElement: model);
		model: model.
	task1 := OPBPMNActivityModel new name: 'T1'.
	task2 := OPBPMNActivityModel new name: 'T2'.
	flow := OPBPMNFlowModel from: task1 to: task2.
	task1 addFlow: flow.
	task2 addFlow: flow.
	model
		add: task1;
		add: task2.
	diagramController showAllElements.
	theme := diagramController diagramElement diagramTheme.
	session := OPValidationSession diagramController: diagramController validator: controller.
	session run.
	session selectObject: model.
	session selectObject: flow.
	session selectObject: task1.
	task1Shape := (diagramController controllerForModel: task1) roassalShape.
	self assert: task1Shape borderColor equals: theme selectionHighlightColor.
	session clearHighlights.
	self assert: task1Shape borderColor equals: theme inkColor
]

{ #category : 'tests - ui' }
OPBPMNValidationComprehensiveRulesTest >> testValidationSessionHighlightsPoolWithErrorsLosslessly [

	| project projectController diagramController pool poolController session theme |
	project := OPProject new.
	project addModel: model.
	projectController := OPProjectController forProject: project.
	diagramController := OPBPMNDiagramController new.
	projectController addDiagramController: diagramController.
	diagramController
		canvasPresenter: (OPCanvasPresenter new
				 canvas: RSCanvas new;
				 yourself);
		diagramElement: (OPOpenPonkDiagram forModelElement: model);
		model: model.
	pool := OPBPMNPoolModel new name: 'Invalid WhiteBox'.
	pool add: (OPBPMNActivityModel new name: 'Task').
	pool addFlow: (OPBPMNMessageFlowModel from: pool to: (OPBPMNPoolModel new name: 'Other')).
	model add: pool.
	diagramController showAllElements.
	theme := diagramController diagramElement diagramTheme.
	poolController := diagramController controllerForModel: pool.
	session := OPValidationSession diagramController: diagramController validator: controller.
	session run.
	self assert: poolController roassalShape borderColor equals: theme errorColor.
	self assert: poolController diagramElement localStyle identicalTo: nil.
	session clearHighlights.
	self assert: poolController roassalShape borderColor equals: theme inkColor
]

{ #category : 'tests - process' }
OPBPMNValidationComprehensiveRulesTest >> testWhiteBoxPoolMissingActivityTriggersPR02EvenWhenAnotherPoolHasActivity [
	| completePool emptyProcessPool start1 task1 end1 start2 end2 results |
	completePool := OPBPMNPoolModel new name: 'Complete Pool'.
	start1 := OPBPMNStartEventModel new name: 'Start 1'.
	task1 := OPBPMNActivityModel new name: 'Task 1'.
	end1 := OPBPMNEndEventModel new name: 'End 1'.
	completePool add: start1; add: task1; add: end1.

	emptyProcessPool := OPBPMNPoolModel new name: 'Pool Without Activity'.
	start2 := OPBPMNStartEventModel new name: 'Start 2'.
	end2 := OPBPMNEndEventModel new name: 'End 2'.
	emptyProcessPool add: start2; add: end2.

	model add: completePool; add: emptyProcessPool.
	results := controller validate: model.
	self
		assert: (results errors anySatisfy: [ :each |
			(each messageText includesSubstring: 'PR02') and: [
				each objectReference == emptyProcessPool or: [ each objectReference == model ] ] ])
		description: 'White-box pool without any activity must trigger PR02 error even when another pool has an activity'
]

{ #category : 'tests - process' }
OPBPMNValidationComprehensiveRulesTest >> testWhiteBoxPoolMissingStartOrEndEventTriggersPR07EvenWhenAnotherPoolIsComplete [
	| completePool incompletePool start1 task1 end1 task2 results |
	completePool := OPBPMNPoolModel new name: 'Complete Pool'.
	start1 := OPBPMNStartEventModel new name: 'Start 1'.
	task1 := OPBPMNActivityModel new name: 'Task 1'.
	end1 := OPBPMNEndEventModel new name: 'End 1'.
	completePool add: start1; add: task1; add: end1.

	incompletePool := OPBPMNPoolModel new name: 'Incomplete Pool'.
	task2 := OPBPMNActivityModel new name: 'Task 2'.
	incompletePool add: task2.

	model add: completePool; add: incompletePool.
	results := controller validate: model.
	self
		assert: (results warnings anySatisfy: [ :each |
			(each messageText includesSubstring: 'PR07') and: [
				each objectReference == incompletePool or: [ each objectReference == model ] ] ])
		description: 'White-box pool missing start and end events must trigger PR07 warning even when another pool has them'
]

{ #category : 'tests - pools' }
OPBPMNValidationComprehensiveRulesTest >> testWhiteBoxPoolWithAssociationDoesNotTriggerPR05 [

	| pool annotation association results |
	pool := OPBPMNPoolModel new name: 'Pool'.
	pool add: (OPBPMNActivityModel new name: 'Task').
	annotation := OPBPMNAnnotationModel new text: 'Note'.
	association := OPBPMNAssociationModel new.
	association source: annotation.
	association target: pool.
	pool addAssociation: association.
	results := OPBPMNPR05BlackBoxIncomingMessage validate: pool inModel: model.
	self assertEmpty: results
]

{ #category : 'tests - pools' }
OPBPMNValidationComprehensiveRulesTest >> testWhiteBoxPoolWithAssociationDoesNotTriggerPR06 [

	| pool annotation association results |
	pool := OPBPMNPoolModel new name: 'Pool'.
	pool add: (OPBPMNActivityModel new name: 'Task').
	annotation := OPBPMNAnnotationModel new text: 'Note'.
	association := OPBPMNAssociationModel new.
	association source: pool.
	association target: annotation.
	pool addAssociation: association.
	results := OPBPMNPR06BlackBoxOutgoingMessage validate: pool inModel: model.
	self assertEmpty: results
]

{ #category : 'tests - pools' }
OPBPMNValidationComprehensiveRulesTest >> testWhiteBoxPoolWithIncomingMessageFlowTriggersPR05Error [

	| whiteBoxPool blackBoxPool task messageFlow results |
	whiteBoxPool := OPBPMNPoolModel new name: 'White Box'.
	task := OPBPMNActivityModel new name: 'Inner Task'.
	whiteBoxPool add: task.
	blackBoxPool := OPBPMNPoolModel new name: 'External Partner'.
	messageFlow := OPBPMNMessageFlowModel from: blackBoxPool to: whiteBoxPool.
	messageFlow name: 'Request'.
	blackBoxPool addFlow: messageFlow.
	whiteBoxPool addFlow: messageFlow.
	model
		add: whiteBoxPool;
		add: blackBoxPool.

	results := controller validate: model.
	self
		assert: (results errors anySatisfy: [ :each |
				 each objectReference == whiteBoxPool and: [ each messageText includesSubstring: 'PR05' ] ])
		description: 'White-box pool with incoming Message Flow must trigger PR05 error'
]
