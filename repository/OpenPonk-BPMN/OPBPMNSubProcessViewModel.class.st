"
I map the underlying BPMN SubProcess model to its UI representation, manage its property forms, and expose its contained child elements.
"
Class {
	#name : 'OPBPMNSubProcessViewModel',
	#superclass : 'OPBPMNSemanticNodeViewModel',
	#category : 'OpenPonk-BPMN-ViewModels',
	#package : 'OpenPonk-BPMN',
	#tag : 'ViewModels'
}

{ #category : 'accessing' }
OPBPMNSubProcessViewModel class >> modelClass [ ^ OPBPMNSubProcessModel
]

{ #category : 'forms' }
OPBPMNSubProcessViewModel >> buildEditorForm: aForm [

	super buildEditorForm: aForm.
	self
		bindTypeDroplistOn: aForm
		label: 'Marker'
		items: #( #None #MarkerParallel #MarkerSequential #MarkerLoop #MarkerCompensation #MarkerAdhoc )
]

{ #category : 'accessing' }
OPBPMNSubProcessViewModel >> icon [ ^ OPBPMNIcon current expandedSubprocess
]

{ #category : 'testing' }
OPBPMNSubProcessViewModel >> isNameMultiline [
	^ true
]

{ #category : 'forms' }
OPBPMNSubProcessViewModel >> typeIconFor: aType [
	aType = OPBPMNNodeType None ifTrue: [
		^ OPBPMNIcon current activityNone ].
	aType = OPBPMNNodeType MarkerParallel ifTrue: [
		^ OPBPMNIcon current markerParallel ].
	aType = OPBPMNNodeType MarkerSequential ifTrue: [
		^ OPBPMNIcon current markerSequential ].
	aType = OPBPMNNodeType MarkerLoop ifTrue: [
		^ OPBPMNIcon current markerLoop ].
	aType = OPBPMNNodeType MarkerCompensation ifTrue: [
		^ OPBPMNIcon current markerCompensation ].
	aType = OPBPMNNodeType MarkerAdhoc ifTrue: [
		^ OPBPMNIcon current markerAdhoc ].
	^ super typeIconFor: aType
]
