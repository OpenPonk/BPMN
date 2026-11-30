"
I am a unit test class verifying the AN05LabelValidation validation rule. I ensure it correctly detects missing descriptive labels on essential BPMN elements.
"
Class {
	#name : 'OPBPMNAN05ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNAN05ValidationTest >> expectedTargetClass [

	^ OPBPMNSemanticNodeModel
]

{ #category : 'running' }
OPBPMNAN05ValidationTest >> ruleClass [

	^ OPBPMNAN05LabelValidation
]
