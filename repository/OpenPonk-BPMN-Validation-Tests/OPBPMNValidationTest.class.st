"
I am a unit test class verifying the base behavior of the OPBPMNValidation framework, specifically testing the interface and abstract mechanisms for model object validation.
"
Class {
	#name : 'OPBPMNValidationTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-BPMN-Validation-Tests-Rules',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Rules'
}

{ #category : 'tests' }
OPBPMNValidationTest >> testAbstractRuleRejectsUnrelatedObjectAndReturnsEmpty [

	self deny: (OPBPMNValidationRule canValidate: Object new) description: 'Abstract BPMN rule must reject arbitrary objects'.
	self assertEmpty: (OPBPMNValidationRule validate: Object new inModel: nil)
]

{ #category : 'tests' }
OPBPMNValidationTest >> testExampleOrderFulfillmentHasZeroValidationErrorsAndZeroWarnings [

	| exampleModel results |
	exampleModel := OPBPMNExamples exampleOrderFulfillment.
	results := OPBPMNModelValidator new validate: exampleModel.
	self assertEmpty: (results errors collect: #messageText as: Array) sorted.
	self assertEmpty: (results warnings collect: #messageText as: Array) sorted
]

{ #category : 'tests' }
OPBPMNValidationTest >> testIsAbstract [

	self assert: OPBPMNValidationRule isAbstract description: 'Base OPBPMNValidationRule class must report itself as abstract'.
	self deny: OPBPMNAC01MessageReceive isAbstract description: 'Concrete BPMN validation rule must not report itself as abstract'
]

{ #category : 'tests' }
OPBPMNValidationTest >> testRuleNameStripsOPBPMNPrefix [

	self assert: OPBPMNAC01MessageReceive ruleName equals: 'AC01MessageReceive'.
	self assert: OPBPMNPR2347ProcessErrors ruleName equals: 'PR2347ProcessErrors'
]

{ #category : 'tests' }
OPBPMNValidationTest >> testValidateModelWithLanesDoesNotReportMissingActivityOrStartEvent [

	| validator results exampleModel modelErrors modelWarnings |
	validator := OPBPMNModelValidator new.
	exampleModel := OPBPMNExamples exampleOrderFulfillment.
	results := validator validate: exampleModel.

	modelErrors := results errors select: [ :each | each objectReference = exampleModel ].
	modelWarnings := results warnings select: [ :each | each objectReference = exampleModel ].

	self assertEmpty: (modelErrors collect: #messageText as: Array).
	self assertEmpty: (modelWarnings collect: #messageText as: Array)
]
