"
I render a BPMN Message Flow, drawing a dashed directional line with an open arrowhead and a circular tail marker.
"
Class {
	#name : 'OPBPMNMessageFlowShape',
	#superclass : 'OPBPMNAbstractFlowShape',
	#category : 'OpenPonk-BPMN-DiagramElements',
	#package : 'OpenPonk-BPMN',
	#tag : 'DiagramElements'
}

{ #category : 'hooks' }
OPBPMNMessageFlowShape >> headMarker [

	^ (RSShapeFactory polygonWithPoints: (Array
				    with: 5 @ 10
				    with: 0 @ 5
				    with: -5 @ 10
				    with: 0 @ 0))
		  border: (RSBorder new
				   color: self diagramTheme inkColor;
				   width: 1);
		  color: self diagramTheme surfaceColor;
		  yourself
]

{ #category : 'rendering' }
OPBPMNMessageFlowShape >> renderBasicShape [

	^ super renderBasicShape
		  markerStart: self tailMarker;
		  markerEnd: self headMarker;
		  dashed;
		  yourself
]

{ #category : 'hooks' }
OPBPMNMessageFlowShape >> tailMarker [

	^ RSCircle new
		  size: 8;
		  border: (RSBorder new
				   color: self diagramTheme inkColor;
				   width: 1);
		  color: self diagramTheme surfaceColor;
		  yourself
]

{ #category : 'rendering' }
OPBPMNMessageFlowShape >> updateMarkersFromTheme [

	roassalShape
		markerStart: self tailMarker;
		markerEnd: self headMarker
]
