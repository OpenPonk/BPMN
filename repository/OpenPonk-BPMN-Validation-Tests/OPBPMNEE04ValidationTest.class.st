"
I am a unit test class verifying the EE04MessageOther validation rule. I ensure it correctly identifies invalid outgoing messages on End Events other than explicit Message End Events.
"
Class {
	#name : 'OPBPMNEE04ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNEE04ValidationTest >> expectedTargetClass [

	^ OPBPMNEndEventModel
]

{ #category : 'running' }
OPBPMNEE04ValidationTest >> ruleClass [

	^ OPBPMNEE04MessageOther
]
