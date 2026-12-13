"
I am the abstract base edge shape for BPMN flows. I provide common rendering hooks and structural management for derived flows like Sequence Flows and Message Flows.
"
Class {
	#name : 'OPBPMNAbstractFlowShape',
	#superclass : 'OPEdge',
	#category : 'OpenPonk-BPMN-DiagramElements',
	#package : 'OpenPonk-BPMN',
	#tag : 'DiagramElements'
}

{ #category : 'reacting' }
OPBPMNAbstractFlowShape >> associationCreated: anAssociation [

	"do nothing"
]

{ #category : 'accessing' }
OPBPMNAbstractFlowShape >> borderColor [

	^ roassalShape ifNotNil: [ :activeShape | activeShape color ] ifNil: [ self diagramTheme inkColor ]
]

{ #category : 'initialization' }
OPBPMNAbstractFlowShape >> createOwnedElementsWithoutController [
	self ownedElements ifNotEmpty: [ ^ self ].
	super createOwnedElementsWithoutController.
	OPBPMNEdgeLabel in: self
]

{ #category : 'rendering' }
OPBPMNAbstractFlowShape >> renderBasicShape [

	^ OPRSPolyline new
		  withBorderAttachPoint;
		  controlPointsController: OPRSDraggableCPController new;
		  addInteraction: OPRSDraggableControlPoints;
		  color: self diagramTheme inkColor;
		  from: self source roassalShape;
		  to: self target roassalShape;
		  yourself
]

{ #category : 'accessing' }
OPBPMNAbstractFlowShape >> strokeColor: aColor [

	self isRendered ifFalse: [ ^ self ].
	self roassalShape color: (self diagramTheme adaptStrokeColor: aColor).
	self updateMarkersFromTheme
]

{ #category : 'rendering' }
OPBPMNAbstractFlowShape >> updateMarkersFromTheme [
	"Subclasses with directional markers override this hook to refresh marker colors for the current theme."

	
]

{ #category : 'rendering' }
OPBPMNAbstractFlowShape >> updateRenderFromTheme [

	self isRendered ifFalse: [ ^ self ].
	roassalShape color: self diagramTheme inkColor.
	self updateMarkersFromTheme.
	super updateRenderFromTheme.
	roassalShape signalUpdate
]
