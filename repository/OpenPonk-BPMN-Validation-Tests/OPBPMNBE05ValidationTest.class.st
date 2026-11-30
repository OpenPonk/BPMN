"
I am a unit test class verifying the BE05ErrorNonInterrupting validation rule. I ensure it correctly detects and flags non-interrupting error boundary events.
"
Class {
	#name : 'OPBPMNBE05ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNBE05ValidationTest >> expectedTargetClass [

	^ OPBPMNBoundaryEventModel
]

{ #category : 'running' }
OPBPMNBE05ValidationTest >> ruleClass [

	^ OPBPMNBE05ErrorNonInterrupting
]
