"
I am a unit test class verifying the BE04BoundaryEscalationSibling validation rule. I ensure it correctly enforces constraints against having multiple escalation boundary events attached to the same activity.
"
Class {
	#name : 'OPBPMNBE04ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNBE04ValidationTest >> expectedTargetClass [

	^ OPBPMNBoundaryEventModel
]

{ #category : 'running' }
OPBPMNBE04ValidationTest >> ruleClass [

	^ OPBPMNBE04BoundaryEscalationSibling
]
