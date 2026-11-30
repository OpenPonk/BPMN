"
A model command that clears all visual validation error markers from the active BPMN diagram.
"
Class {
	#name : 'OPBPMNRemoveValidationHighlightsCommand',
	#superclass : 'OPRemoveValidationHighlightsCommand',
	#category : 'OpenPonk-BPMN-Validation-Commands',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Commands'
}

{ #category : 'testing' }
OPBPMNRemoveValidationHighlightsCommand class >> canBeExecutedInEditor: anEditor [
	"Answers true only for editors of the BPMN plugin."

	^ anEditor plugin isKindOf: OPBPMNPlugin
]

{ #category : 'activation' }
OPBPMNRemoveValidationHighlightsCommand class >> modelMenuActivation [
	<classAnnotation>
	^ OPModelMenuActivation
		byItemOf: OPBPMNValidationMenuGroup
		order: 20
		for: OPEditor
]
