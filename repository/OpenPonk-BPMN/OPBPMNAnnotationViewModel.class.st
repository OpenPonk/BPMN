"
I am the ViewModel for BPMN TextAnnotations. I bridge the underlying annotation text model with the UI diagram representation and property forms.
"
Class {
	#name : 'OPBPMNAnnotationViewModel',
	#superclass : 'OPModelObjectViewModel',
	#category : 'OpenPonk-BPMN-ViewModels',
	#package : 'OpenPonk-BPMN',
	#tag : 'ViewModels'
}

{ #category : 'accessing' }
OPBPMNAnnotationViewModel class >> modelClass [ ^ OPBPMNAnnotationModel
]

{ #category : 'forms' }
OPBPMNAnnotationViewModel >> buildEditorForm: aForm [

	aForm bindText: 'Text' property: #text
]

{ #category : 'accessing' }
OPBPMNAnnotationViewModel >> childrenModels [
	"Answers contained elements and outgoing associations owned by this annotation."

	^ self model elements asArray , self model outgoing asArray
]

{ #category : 'accessing' }
OPBPMNAnnotationViewModel >> icon [

	^ OPApplication current iconNamed: #smallLeftFlush
]

{ #category : 'printing' }
OPBPMNAnnotationViewModel >> nameOfModel [

	^ self model text ifNil: [ '' ]
]
