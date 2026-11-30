"
I am a unit test class verifying the EE03MessageSend validation rule. I ensure it correctly identifies missing or invalid outgoing message flows on Message End Events.
"
Class {
	#name : 'OPBPMNEE03ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNEE03ValidationTest >> expectedTargetClass [

	^ OPBPMNEndEventModel
]

{ #category : 'running' }
OPBPMNEE03ValidationTest >> ruleClass [

	^ OPBPMNEE03MessageSend
]
