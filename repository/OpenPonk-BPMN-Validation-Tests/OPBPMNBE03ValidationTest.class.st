"
I am a unit test class verifying the BE03BoundaryErrorSibling validation rule. I ensure it correctly enforces constraints against having multiple error boundary events attached to the same activity.
"
Class {
	#name : 'OPBPMNBE03ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNBE03ValidationTest >> expectedTargetClass [

	^ OPBPMNBoundaryEventModel
]

{ #category : 'running' }
OPBPMNBE03ValidationTest >> ruleClass [

	^ OPBPMNBE03BoundaryErrorSibling
]
