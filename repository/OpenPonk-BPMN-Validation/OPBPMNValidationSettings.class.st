"
Pharo system settings integration registering all BPMN validation rules under the OpenPonk settings group.
"
Class {
	#name : 'OPBPMNValidationSettings',
	#superclass : 'Object',
	#category : 'OpenPonk-BPMN-Validation-Settings',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Settings'
}

{ #category : 'settings' }
OPBPMNValidationSettings class >> settingsOn: aBuilder [

	<systemsettings>
	(aBuilder group: #bpmnValidations)
		label: 'BPMN Validations';
		parent: #openponk;
		order: 230.
	OPValidationSettings addSettingsFor: OPBPMNModelValidator new allRules to: aBuilder inGroup: #bpmnValidations
]
