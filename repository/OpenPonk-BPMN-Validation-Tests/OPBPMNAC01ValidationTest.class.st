"
I am a unit test class verifying the AC01MessageReceive validation rule. I ensure it correctly identifies structural violations regarding incoming message flows on Receive Tasks.
"
Class {
	#name : 'OPBPMNAC01ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNAC01ValidationTest >> expectedTargetClass [

	^ OPBPMNActivityModel
]

{ #category : 'running' }
OPBPMNAC01ValidationTest >> ruleClass [

	^ OPBPMNAC01MessageReceive
]
