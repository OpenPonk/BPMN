"
I am a unit test class verifying the AN04LabeledMessageFlow validation rule. I ensure it correctly warns when message flows lack explicit descriptive labels.
"
Class {
	#name : 'OPBPMNAN04ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNAN04ValidationTest >> expectedTargetClass [

	^ OPBPMNSemanticNodeModel
]

{ #category : 'running' }
OPBPMNAN04ValidationTest >> ruleClass [

	^ OPBPMNAN04LabeledMessageFlow
]
