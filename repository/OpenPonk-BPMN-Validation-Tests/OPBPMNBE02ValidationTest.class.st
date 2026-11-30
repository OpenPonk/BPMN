"
I am a unit test class verifying the BE02OneSequenceFlow validation rule. I ensure it correctly enforces that a boundary event has exactly one outgoing sequence flow.
"
Class {
	#name : 'OPBPMNBE02ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNBE02ValidationTest >> expectedTargetClass [

	^ OPBPMNBoundaryEventModel
]

{ #category : 'running' }
OPBPMNBE02ValidationTest >> ruleClass [

	^ OPBPMNBE02OneSequenceFlow
]
