"
I am a unit test class verifying the GW02Splitting validation rule. I ensure it correctly checks that diverging gateways actually possess multiple outgoing sequence flows.
"
Class {
	#name : 'OPBPMNGW02ValidationTest',
	#superclass : 'OPBPMNAbstractValidationTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'running' }
OPBPMNGW02ValidationTest >> expectedTargetClass [

	^ OPBPMNGatewayModel
]

{ #category : 'running' }
OPBPMNGW02ValidationTest >> ruleClass [

	^ OPBPMNGW02Splitting
]
