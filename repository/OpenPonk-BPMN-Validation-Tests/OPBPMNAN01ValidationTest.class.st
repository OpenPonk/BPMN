"
I am a unit test class verifying the AN01FlowNodeIncomingFlow validation rule. I ensure it correctly detects standard flow nodes missing at least one incoming sequence flow.
"
Class {
	#name : 'OPBPMNAN01ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNAN01ValidationTest >> expectedTargetClass [

	^ OPBPMNFlowNodeModel
]

{ #category : 'running' }
OPBPMNAN01ValidationTest >> ruleClass [

	^ OPBPMNAN01FlowNodeIncomingFlow
]
