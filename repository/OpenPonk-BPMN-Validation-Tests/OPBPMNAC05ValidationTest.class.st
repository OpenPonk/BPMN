"
I am a unit test class verifying the AC05ActivityMergingFlows validation rule. I ensure it correctly warns when an activity has multiple incoming sequence flows without a merging gateway.
"
Class {
	#name : 'OPBPMNAC05ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNAC05ValidationTest >> expectedTargetClass [

	^ OPBPMNActivityModel
]

{ #category : 'running' }
OPBPMNAC05ValidationTest >> ruleClass [

	^ OPBPMNAC05ActivityMergingFlows
]
