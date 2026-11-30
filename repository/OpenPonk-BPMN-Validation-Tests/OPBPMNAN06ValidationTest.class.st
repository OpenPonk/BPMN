"
I am a unit test class verifying the AN06OnlyConditionalFlow validation rule. I ensure it correctly warns when nodes have only conditional outgoing flows without a default flow fallback.
"
Class {
	#name : 'OPBPMNAN06ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNAN06ValidationTest >> expectedTargetClass [

	^ OPBPMNFlowNodeModel
]

{ #category : 'running' }
OPBPMNAN06ValidationTest >> ruleClass [

	^ OPBPMNAN06OnlyConditionalFlow
]
