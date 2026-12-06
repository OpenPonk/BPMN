"
I map the underlying BPMN Start Event model to its UI representation and configure its Magritte property forms.
"
Class {
	#name : 'OPBPMNStartEventViewModel',
	#superclass : 'OPBPMNSemanticNodeViewModel',
	#category : 'OpenPonk-BPMN-ViewModels',
	#package : 'OpenPonk-BPMN',
	#tag : 'ViewModels'
}

{ #category : 'accessing' }
OPBPMNStartEventViewModel class >> modelClass [ ^ OPBPMNStartEventModel
]

{ #category : 'forms' }
OPBPMNStartEventViewModel >> buildEditorForm: aForm [

	super buildEditorForm: aForm.
	self
		bindTypeDroplistOn: aForm
		label: 'Type'
		items: #( #None #Receive #Timer #Escalation #Conditional #Error #Compensation #Signal #Multiple #ParallelMultiple ).
	aForm bindCheckbox: 'Is Non-Interrupting' property: #isNonInterrupting.
	self model type = OPBPMNNodeType Timer ifFalse: [ ^ self ].
	self bindTimerFieldsOn: aForm
]

{ #category : 'accessing' }
OPBPMNStartEventViewModel >> icon [ ^ OPBPMNIcon current startEvent
]

{ #category : 'accessing' }
OPBPMNStartEventViewModel >> structuralPropertySelectors [
	^ #( #type )
]

{ #category : 'forms' }
OPBPMNStartEventViewModel >> typeIconFor: aType [
	aType = OPBPMNNodeType None ifTrue: [
		^ OPBPMNIcon current activityNone ].
	aType = OPBPMNNodeType Receive ifTrue: [
		^ OPBPMNIcon current activityReceiveSquare ].
	aType = OPBPMNNodeType Timer ifTrue: [
		^ OPBPMNIcon current eventTimer ].
	aType = OPBPMNNodeType Escalation ifTrue: [
		^ OPBPMNIcon current eventEscalation ].
	aType = OPBPMNNodeType Conditional ifTrue: [
		^ OPBPMNIcon current eventCondition ].
	aType = OPBPMNNodeType Error ifTrue: [
		^ OPBPMNIcon current eventError ].
	aType = OPBPMNNodeType Compensation ifTrue: [
		^ OPBPMNIcon current eventCatchCompensation ].
	aType = OPBPMNNodeType Signal ifTrue: [
		^ OPBPMNIcon current eventSignal ].
	aType = OPBPMNNodeType Multiple ifTrue: [
		^ OPBPMNIcon current eventMultiple ].
	aType = OPBPMNNodeType ParallelMultiple ifTrue: [
		^ OPBPMNIcon current eventParallelMultiple ].
	^ super typeIconFor: aType
]
