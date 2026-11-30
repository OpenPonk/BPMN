"
Tests for OPBPMNModelValidator verifying rule discovery, recursive node collection, model context resolution, process-level validation, and rule enable/disable filtering.
"
Class {
	#name : 'OPBPMNModelValidatorTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-BPMN-Validation-Tests-Validators',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Validators'
}

{ #category : 'running' }
OPBPMNModelValidatorTest >> tearDown [

	OPValidationSettings resetDefault.
	super tearDown
]

{ #category : 'tests' }
OPBPMNModelValidatorTest >> testAllRulesDiscoversAllConcreteBPMNValidationRules [

	| validator rules |
	validator := OPBPMNModelValidator new.
	rules := validator allRules.
	self assert: rules size equals: 36.
	self
		assert: (rules allSatisfy: [ :eachRule | (eachRule inheritsFrom: OPBPMNValidationRule) and: [ eachRule isAbstract not ] ])
		description: 'All discovered BPMN rules must be concrete subclasses of OPBPMNValidationRule'.
	self assertCollection: rules includesAll: {
			OPBPMNAN01FlowNodeIncomingFlow.
			OPBPMNGW02Splitting.
			OPBPMNPR2347ProcessErrors }
]

{ #category : 'tests' }
OPBPMNModelValidatorTest >> testDisabledRulesAreSkippedDuringValidation [

	| model activity validator enabledResults disabledResults |
	model := OPBPMNModel new.
	activity := OPBPMNActivityModel new.
	model add: activity.
	validator := OPBPMNModelValidator new.

	enabledResults := validator validate: model.
	self
		assert: (enabledResults warnings anySatisfy: [ :each | each rule class == OPBPMNAN05LabelValidation ])
		description: 'Enabled OPBPMNAN05LabelValidation should report warning on unlabeled activity'.
	self
		assert: (enabledResults messages anySatisfy: [ :each | each rule class == OPBPMNPR2347ProcessErrors ])
		description: 'Enabled OPBPMNPR2347ProcessErrors should report process-level findings on incomplete model'.

	OPBPMNAN05LabelValidation isEnabled: false.
	OPBPMNPR2347ProcessErrors isEnabled: false.
	disabledResults := validator validate: model.
	self
		deny: (disabledResults warnings anySatisfy: [ :each | each rule class == OPBPMNAN05LabelValidation ])
		description: 'Disabled OPBPMNAN05LabelValidation must be skipped by OPBPMNModelValidator'.
	self
		deny: (disabledResults messages anySatisfy: [ :each | each rule class == OPBPMNPR2347ProcessErrors ])
		description: 'Disabled OPBPMNPR2347ProcessErrors must be skipped by OPBPMNModelValidator'
]

{ #category : 'tests' }
OPBPMNModelValidatorTest >> testModelContextTitleAndDocumentationUrl [

	| validator model pool activity |
	validator := OPBPMNModelValidator new.
	model := OPBPMNModel new.
	pool := OPBPMNPoolModel new.
	activity := OPBPMNActivityModel new.
	pool add: activity.
	model add: pool.
	self assert: (validator modelContextFor: model) identicalTo: model.
	self assert: (validator modelContextFor: pool) identicalTo: model.
	self assert: validator title equals: 'BPMN Validation Results'.
	self assert: validator documentationUrl equals: 'https://github.com/OpenPonk/BPMN/blob/master/docs/validation-rules.md'
]

{ #category : 'tests' }
OPBPMNModelValidatorTest >> testRuleDocumentationUrlsAndMessageReferences [

	| baseUrl validator model pool looseActivity processResults activityResults |
	baseUrl := 'https://github.com/OpenPonk/BPMN/blob/master/docs/validation-rules.md'.
	validator := OPBPMNModelValidator new.
	self assert: OPBPMNValidationRule documentationUrl equals: ''.
	self assert: OPBPMNPR2347ProcessErrors documentationUrl equals: baseUrl , '#process-pool'.
	validator allRules reject: [ :eachRule | eachRule == OPBPMNPR2347ProcessErrors ] thenDo: [ :eachRule |
			| expectedUrl |
			expectedUrl := String streamContents: [ :stream |
					               stream << baseUrl.
					               stream << '#'.
					               stream << (eachRule ruleName first: 4) asLowercase ].
			self assert: eachRule documentationUrl equals: expectedUrl ].

	model := OPBPMNModel new.
	pool := OPBPMNPoolModel new.
	pool add: OPBPMNGatewayModel new.
	looseActivity := OPBPMNActivityModel new.
	model
		add: pool;
		add: looseActivity.
	processResults := OPValidationResults new.
	processResults addResults: (OPBPMNPR2347ProcessErrors validate: model inModel: model).
	self assertCollection: (processResults messages collect: #documentationReference) hasSameElements: {
			(baseUrl , '#pr02').
			(baseUrl , '#pr04').
			(baseUrl , '#pr07') }.

	activityResults := OPBPMNAN01FlowNodeIncomingFlow validate: looseActivity inModel: model.
	self assert: activityResults size equals: 1.
	self assert: activityResults first documentationReference equals: baseUrl , '#an01'
]

{ #category : 'tests' }
OPBPMNModelValidatorTest >> testValidateIncompleteModelReportsElementAndProcessDiagnostics [

	| activity dataObject model validator results |
	activity := OPBPMNActivityModel new.
	dataObject := OPBPMNDataObjectModel new.
	model := OPBPMNModel new.
	model addAll: {
			activity.
			dataObject }.
	validator := OPBPMNModelValidator new.
	results := validator validate: model.
	self assert: results class identicalTo: OPValidationResults.
	self assert: (results hasErrorsFor: activity) description: 'Unconnected activity must produce validation errors'.
	self deny: (results hasErrorsFor: dataObject) description: 'Data object must not produce validation errors'.
	self assert: (results hasWarningsFor: model) description: 'Model without start and end events must produce process warning'.
	self deny: (results hasErrorsFor: model) description: 'Model with activity must not produce process errors'.
	self assertCollection: (results errors collect: [ :each | each rule class ]) hasSameElements: {
			OPBPMNAN01FlowNodeIncomingFlow.
			OPBPMNAN02FlowNodeOutgoingFlow }.
	self assertCollection: (results warnings collect: [ :each | each rule class -> each objectReference ]) hasSameElements: {
			(OPBPMNAN05LabelValidation -> activity).
			(OPBPMNAN05LabelValidation -> dataObject).
			(OPBPMNAN07UnconnectedArtifactOrData -> dataObject).
			(OPBPMNPR2347ProcessErrors -> model) }
]

{ #category : 'tests' }
OPBPMNModelValidatorTest >> testValidateProcessRuleAloneOnIncompleteAndCompleteModel [

	| activity dataObject startEvent endEvent model results |
	activity := OPBPMNActivityModel new.
	dataObject := OPBPMNDataObjectModel new.
	startEvent := OPBPMNStartEventModel new.
	endEvent := OPBPMNEndEventModel new.
	model := OPBPMNModel new.
	model addAll: {
			activity.
			dataObject }.
	results := OPValidationResults new.
	results addResults: (OPBPMNPR2347ProcessErrors validate: model inModel: model).
	self assert: (results hasWarningsFor: model) description: 'Model missing start and end events must have PR07 process warning'.
	self deny: (results hasErrorsFor: model) description: 'Model with an activity must not have process errors'.
	self
		assertCollection: (results warnings collect: [ :each | each rule class -> each objectReference ])
		hasSameElements: { (OPBPMNPR2347ProcessErrors -> model) }.

	model
		add: startEvent;
		add: endEvent.
	self assertEmpty: (OPBPMNPR2347ProcessErrors validate: model inModel: model)
]

{ #category : 'tests' }
OPBPMNModelValidatorTest >> testValidatedObjectsInCollectsNestedContainerNodesRecursively [

	| validator model pool lane subProcess activity annotation |
	validator := OPBPMNModelValidator new.
	model := OPBPMNModel new.
	pool := OPBPMNPoolModel new.
	lane := OPBPMNLaneModel new.
	subProcess := OPBPMNSubProcessModel new.
	activity := OPBPMNActivityModel new.
	annotation := OPBPMNAnnotationModel new.
	subProcess add: activity.
	lane add: subProcess.
	pool add: lane.
	model
		add: pool;
		add: annotation.
	self assertCollection: (validator validatedObjectsIn: model) hasSameElements: {
			pool.
			lane.
			subProcess.
			activity.
			annotation }
]
