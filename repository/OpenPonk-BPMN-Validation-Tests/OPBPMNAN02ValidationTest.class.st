"
I am a unit test class verifying the AN02FlowNodeOutgoingFlow validation rule. I ensure it correctly detects standard flow nodes missing at least one outgoing sequence flow.
"
Class {
	#name : 'OPBPMNAN02ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNAN02ValidationTest >> expectedTargetClass [

	^ OPBPMNFlowNodeModel
]

{ #category : 'running' }
OPBPMNAN02ValidationTest >> ruleClass [

	^ OPBPMNAN02FlowNodeOutgoingFlow
]
