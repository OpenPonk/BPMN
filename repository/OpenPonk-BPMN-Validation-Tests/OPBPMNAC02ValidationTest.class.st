"
I am a unit test class verifying the AC02MessageSend validation rule. I ensure it correctly identifies structural violations regarding outgoing message flows on Send Tasks.
"
Class {
	#name : 'OPBPMNAC02ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNAC02ValidationTest >> expectedTargetClass [

	^ OPBPMNActivityModel
]

{ #category : 'running' }
OPBPMNAC02ValidationTest >> ruleClass [

	^ OPBPMNAC02MessageSend
]
