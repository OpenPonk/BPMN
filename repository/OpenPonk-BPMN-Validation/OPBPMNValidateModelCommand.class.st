"
A model command that validates BPMN workflow structural rules and highlights syntactic violations on the canvas.
"
Class {
	#name : 'OPBPMNValidateModelCommand',
	#superclass : 'OPValidateModelCommand',
	#category : 'OpenPonk-BPMN-Validation-Commands',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Commands'
}

{ #category : 'testing' }
OPBPMNValidateModelCommand class >> canBeExecutedInEditor: anEditor [
	"Answers true only for editors of the BPMN plugin."

	^ anEditor plugin isKindOf: OPBPMNPlugin
]

{ #category : 'activation' }
OPBPMNValidateModelCommand class >> modelMenuActivation [
	<classAnnotation>
	^ OPModelMenuActivation
		byItemOf: OPBPMNValidationMenuGroup
		order: 10
		for: OPEditor
]

{ #category : 'accessing' }
OPBPMNValidateModelCommand >> validator [

	^ OPBPMNModelValidator new
]
