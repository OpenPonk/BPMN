"
A Commander 1 menu group that structures BPMN model validation and highlight clearance commands.
"
Class {
	#name : 'OPBPMNValidationMenuGroup',
	#superclass : 'CmdMenuGroup',
	#category : 'OpenPonk-BPMN-Validation-Commands',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Commands'
}

{ #category : 'accessing' }
OPBPMNValidationMenuGroup >> icon [
	"Answers the icon form for the validations submenu."
	^ OPBPMNIcon current logo
]

{ #category : 'accessing' }
OPBPMNValidationMenuGroup >> name [
	"Answers the display name of the validation group."
	^ 'Validations'
]

{ #category : 'accessing' }
OPBPMNValidationMenuGroup >> order [
	"Answers the order priority within the parent menu."
	^ 20
]
