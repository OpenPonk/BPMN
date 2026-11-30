"
Tests for OPBPMNValidationSettings verifying Pharo system settings group registration, clean rule names, descriptions, and Spec settings toggling.
"
Class {
	#name : 'OPBPMNValidationSettingsTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-BPMN-Validation-Tests-Settings',
	#package : 'OpenPonk-BPMN-Validation-Tests',
	#tag : 'Settings'
}

{ #category : 'running' }
OPBPMNValidationSettingsTest >> tearDown [

	OPValidationSettings resetDefault.
	super tearDown
]

{ #category : 'tests' }
OPBPMNValidationSettingsTest >> testBpmnValidationsCategoryCanBeOpenedInSpecSettings [

	| builder settingNode declaration specNode presenter |
	builder := SettingTreeBuilder new.
	OPBPMNValidationSettings settingsOn: builder.
	settingNode := builder nodeList detect: [ :each | each name = #validationRule_OPBPMNAC01MessageReceive ].
	declaration := settingNode settingDeclaration.
	self assert: declaration target identicalTo: OPBPMNAC01MessageReceive.
	self assert: declaration getSelector equals: #isEnabled.
	self assert: declaration setSelector equals: #isEnabled:.
	self assert: declaration label equals: 'AC01MessageReceive'.

	specNode := StSettingNode new
		            declaration: declaration;
		            yourself.
	presenter := specNode asPresenterOn: StSettingDetailPresenter new.
	presenter build.

	presenter value: false.
	self
		deny: OPBPMNAC01MessageReceive isEnabled
		description: 'Toggling Spec settings presenter to false should disable the BPMN validation rule'.
	presenter value: true.
	self
		assert: OPBPMNAC01MessageReceive isEnabled
		description: 'Toggling Spec settings presenter back to true should re-enable the BPMN validation rule'
]

{ #category : 'tests' }
OPBPMNValidationSettingsTest >> testSettingsOnDeclaresAllValidationRules [

	| method pragma builder nodes validationsGroup validationNodes expectedClasses actualClasses sampleDeclaration startupAction |
	method := OPBPMNValidationSettings class >> #settingsOn:.
	pragma := method pragmaAt: #systemsettings.
	self deny: pragma identicalTo: nil.
	self assert: pragma selector equals: #systemsettings.

	builder := SettingTreeBuilder new.
	OPBPMNValidationSettings settingsOn: builder.
	nodes := builder nodeList.

	validationsGroup := nodes detect: [ :each | each name = #bpmnValidations ].
	self assert: validationsGroup parentName equals: #openponk.
	self assert: validationsGroup item order equals: 230.
	self assert: validationsGroup item label equals: 'BPMN Validations'.

	validationNodes := nodes select: [ :each | each parentName = #bpmnValidations ].
	expectedClasses := (OPBPMNModelValidator new allRules sorted: [ :first :second |
		                    first ruleName asString <= second ruleName asString ]) asArray.
	self assert: validationNodes size equals: 36.
	actualClasses := validationNodes collect: [ :each | each settingDeclaration target ].
	self assert: actualClasses asArray equals: expectedClasses.

	validationNodes do: [ :settingNode |
			| declaration |
			declaration := settingNode settingDeclaration.
			self
				assert: declaration target isClass
				description: 'Setting target must be a class for Spec settings and export compatibility'.
			self assert: declaration getSelector equals: #isEnabled.
			self assert: declaration setSelector equals: #isEnabled:.
			self assert: declaration default description: 'Setting default value should be true'.
			self assert: declaration label equals: declaration target ruleName asString.
			self denyEmpty: declaration target documentationUrl.
			self assert: declaration description equals: (OPValidationSettings descriptionFor: declaration target).
			self
				assert: (declaration description includesSubstring: declaration target documentationUrl)
				description: 'Setting description must include the rule documentation anchor URL'.
			self assert: declaration exportSettingAction identicalTo: nil ].

	sampleDeclaration := validationNodes first settingDeclaration.
	sampleDeclaration realValue: false.
	startupAction := sampleDeclaration exportSettingAction.
	self assert: (startupAction isKindOf: StartupAction) description: 'Modified setting should export a StartupAction'
]
