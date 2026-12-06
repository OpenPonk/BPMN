"
I map the underlying BPMN Intermediate Event model to its UI representation and Magritte property forms.
"
Class {
	#name : 'OPBPMNIntermediateEventViewModel',
	#superclass : 'OPBPMNSemanticNodeViewModel',
	#category : 'OpenPonk-BPMN-ViewModels',
	#package : 'OpenPonk-BPMN',
	#tag : 'ViewModels'
}

{ #category : 'accessing' }
OPBPMNIntermediateEventViewModel class >> modelClass [ ^ OPBPMNIntermediateEventModel
]

{ #category : 'forms' }
OPBPMNIntermediateEventViewModel >> buildEditorForm: aForm [

	super buildEditorForm: aForm.
	self
		bindTypeDroplistOn: aForm
		label: 'Type'
		items: #( #Send #Receive #Timer #Escalation #EscalationThrow #Conditional #Link #LinkThrow #Compensation #CompensationThrow
			   #Signal #SignalThrow #Multiple #MultipleThrow #ParallelMultiple #None ).
	self model type = OPBPMNNodeType Timer ifTrue: [ self bindTimerFieldsOn: aForm ].
	self model type = OPBPMNNodeType Send ifFalse: [ ^ self ].
	self bindExecutableAttributeFieldsOn: aForm
]

{ #category : 'accessing' }
OPBPMNIntermediateEventViewModel >> icon [ ^ OPBPMNIcon current intermediateEvent
]

{ #category : 'accessing' }
OPBPMNIntermediateEventViewModel >> structuralPropertySelectors [
	^ #( #type )
]

{ #category : 'forms' }
OPBPMNIntermediateEventViewModel >> typeIconFor: aType [
	aType = OPBPMNNodeType Send ifTrue: [
		^ OPBPMNIcon current activitySendSquare ].
	aType = OPBPMNNodeType Receive ifTrue: [
		^ OPBPMNIcon current activityReceiveSquare ].
	aType = OPBPMNNodeType Timer ifTrue: [
		^ OPBPMNIcon current eventTimer ].
	aType = OPBPMNNodeType Escalation ifTrue: [
		^ OPBPMNIcon current eventEscalation ].
	aType = OPBPMNNodeType EscalationThrow ifTrue: [
		^ OPBPMNIcon current eventEscalationThrow ].
	aType = OPBPMNNodeType Conditional ifTrue: [
		^ OPBPMNIcon current eventCondition ].
	aType = OPBPMNNodeType Link ifTrue: [
		^ OPBPMNIcon current eventLink ].
	aType = OPBPMNNodeType LinkThrow ifTrue: [
		^ OPBPMNIcon current eventLinkThrow ].
	aType = OPBPMNNodeType Compensation ifTrue: [
		^ OPBPMNIcon current eventCatchCompensation ].
	aType = OPBPMNNodeType CompensationThrow ifTrue: [
		^ OPBPMNIcon current eventCompensationThrow ].
	aType = OPBPMNNodeType Signal ifTrue: [
		^ OPBPMNIcon current eventSignal ].
	aType = OPBPMNNodeType SignalThrow ifTrue: [
		^ OPBPMNIcon current eventSignalThrow ].
	aType = OPBPMNNodeType Multiple ifTrue: [
		^ OPBPMNIcon current eventMultiple ].
	aType = OPBPMNNodeType MultipleThrow ifTrue: [
		^ OPBPMNIcon current eventMultipleThrow ].
	aType = OPBPMNNodeType ParallelMultiple ifTrue: [
		^ OPBPMNIcon current eventParallelMultiple ].
	aType = OPBPMNNodeType None ifTrue: [
		^ OPBPMNIcon current activityNone ].
	^ super typeIconFor: aType
]
