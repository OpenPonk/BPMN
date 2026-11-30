"
I am an abstract base test class for verifying specific BPMN validation rules. I provide boilerplate methods to test whether a rule correctly targets and applies to specific model objects.
"
Class {
	#name : 'OPBPMNAbstractValidationTest',
	#superclass : 'OPAbstractValidationRuleTest',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'testing' }
OPBPMNAbstractValidationTest class >> isAbstract [

	^ self == OPBPMNAbstractValidationTest
]

{ #category : 'running' }
OPBPMNAbstractValidationTest >> expectedTargetClass [

	^ self subclassResponsibility
]

{ #category : 'running' }
OPBPMNAbstractValidationTest >> targetInstance [

	^ self expectedTargetClass new
]

{ #category : 'tests' }
OPBPMNAbstractValidationTest >> testCanValidateAcceptsTargetInstance [

	self
		assert: (self ruleClass canValidate: self targetInstance)
		description: 'BPMN validation rule must accept an instance of its target model class'
]

{ #category : 'tests' }
OPBPMNAbstractValidationTest >> testTargetClassMatchesExpected [

	self assert: self ruleClass targetClass identicalTo: self expectedTargetClass
]
