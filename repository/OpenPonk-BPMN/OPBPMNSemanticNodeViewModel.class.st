"
I am the abstract base ViewModel for semantic BPMN nodes (such as activities, gateways, and events). I handle standard UI form building and property descriptions for the Magritte framework.
"
Class {
	#name : 'OPBPMNSemanticNodeViewModel',
	#superclass : 'OPModelObjectViewModel',
	#category : 'OpenPonk-BPMN-ViewModels',
	#package : 'OpenPonk-BPMN',
	#tag : 'ViewModels'
}

{ #category : 'testing' }
OPBPMNSemanticNodeViewModel class >> isAbstract [

	^ self = OPBPMNSemanticNodeViewModel
]

{ #category : 'accessing' }
OPBPMNSemanticNodeViewModel class >> modelClass [ ^ OPBPMNSemanticNodeModel
]

{ #category : 'forms' }
OPBPMNSemanticNodeViewModel >> bindExecutableAttributeFieldsOn: aForm [

	aForm bindTextInput: 'Executable attribute' property: #executableAttribute.
	aForm bindTextInput: 'Executable attribute value' property: #executableAttributeValue
]

{ #category : 'forms' }
OPBPMNSemanticNodeViewModel >> bindTimerFieldsOn: aForm [

	| timerDroplist |
	timerDroplist := aForm bindDroplist: 'Timer type' property: #timerType items: #( #none #timeDate #timeDuration #timeCycle ).
	timerDroplist display: [ :eachTimerType | eachTimerType asString ].
	aForm bindTextInput: 'Timer value' property: #timerValue
]

{ #category : 'forms' }
OPBPMNSemanticNodeViewModel >> bindTypeDroplistOn: aForm label: aLabel items: anItemsCollection [

	| droplist |
	droplist := aForm bindDroplist: aLabel property: #type items: anItemsCollection.
	droplist displayIcon: [ :eachType | self typeIconFor: eachType ].
	droplist display: [ :eachType | eachType asString ].
	^ droplist
]

{ #category : 'forms' }
OPBPMNSemanticNodeViewModel >> buildEditorForm: aForm [

	self isNameMultiline
		ifTrue: [ aForm bindText: 'Name' property: #name ]
		ifFalse: [ aForm bindTextInput: 'Name' property: #name ]
]

{ #category : 'accessing' }
OPBPMNSemanticNodeViewModel >> childrenModels [

	^ self model nodes asArray , self model outgoing asArray
]

{ #category : 'testing' }
OPBPMNSemanticNodeViewModel >> isNameMultiline [
	^ false
]

{ #category : 'forms' }
OPBPMNSemanticNodeViewModel >> typeIconFor: aType [
	^ OPBPMNUnknownNodeTypeError signalForType: aType
]
