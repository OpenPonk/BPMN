"
I map the underlying BPMN Collapsed SubProcess model to its UI representation and Magritte property forms.
"
Class {
	#name : 'OPBPMNCollapsedSubProcessViewModel',
	#superclass : 'OPBPMNSubProcessViewModel',
	#category : 'OpenPonk-BPMN-ViewModels',
	#package : 'OpenPonk-BPMN',
	#tag : 'ViewModels'
}

{ #category : 'accessing' }
OPBPMNCollapsedSubProcessViewModel class >> modelClass [ ^ OPBPMNCollapsedSubProcessModel
]

{ #category : 'forms' }
OPBPMNCollapsedSubProcessViewModel >> buildEditorForm: aForm [

	super buildEditorForm: aForm.
	aForm bindCheckbox: 'Is Call Activity?' property: #isCallActivity
]

{ #category : 'accessing' }
OPBPMNCollapsedSubProcessViewModel >> icon [ ^ OPBPMNIcon current subProcessCollapsed
]
