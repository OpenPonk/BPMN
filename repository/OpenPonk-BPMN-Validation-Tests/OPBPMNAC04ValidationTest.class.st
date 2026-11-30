"
I am a unit test class verifying the AC04MessageSendOther validation rule. I ensure it correctly identifies invalid outgoing messages on activities other than explicit Send Tasks.
"
Class {
	#name : 'OPBPMNAC04ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNAC04ValidationTest >> expectedTargetClass [

	^ OPBPMNActivityModel
]

{ #category : 'running' }
OPBPMNAC04ValidationTest >> ruleClass [

	^ OPBPMNAC04MessageSendOther
]
