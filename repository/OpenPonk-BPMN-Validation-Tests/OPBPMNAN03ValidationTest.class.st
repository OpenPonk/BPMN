"
I am a unit test class verifying the AN03MaxOneDefaultFlow validation rule. I ensure it correctly flags activities or gateways defining more than one default outgoing sequence flow.
"
Class {
	#name : 'OPBPMNAN03ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNAN03ValidationTest >> expectedTargetClass [

	^ OPBPMNFlowNodeModel
]

{ #category : 'running' }
OPBPMNAN03ValidationTest >> ruleClass [

	^ OPBPMNAN03MaxOneDefaultFlow
]
