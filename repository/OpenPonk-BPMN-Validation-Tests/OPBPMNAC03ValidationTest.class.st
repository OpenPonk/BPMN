"
I am a unit test class verifying the AC03MessageReceiveOther validation rule. I ensure it correctly identifies invalid incoming messages on activities other than explicit Receive Tasks.
"
Class {
	#name : 'OPBPMNAC03ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNAC03ValidationTest >> expectedTargetClass [

	^ OPBPMNActivityModel
]

{ #category : 'running' }
OPBPMNAC03ValidationTest >> ruleClass [

	^ OPBPMNAC03MessageReceiveOther
]
