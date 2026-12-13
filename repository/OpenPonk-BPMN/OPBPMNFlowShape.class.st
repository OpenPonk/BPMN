"
I render a standard BPMN Sequence Flow, drawing a solid directional line with a filled arrowhead.
"
Class {
	#name : 'OPBPMNFlowShape',
	#superclass : 'OPBPMNAbstractFlowShape',
	#category : 'OpenPonk-BPMN-DiagramElements',
	#package : 'OpenPonk-BPMN',
	#tag : 'DiagramElements'
}

{ #category : 'hooks' }
OPBPMNFlowShape >> headMarker [

	^ (RSShapeFactory polygonWithPoints: (Array
				    with: 5 @ 10
				    with: 0 @ 5
				    with: -5 @ 10
				    with: 0 @ 0))
		  color: self diagramTheme inkColor;
		  yourself
]

{ #category : 'rendering' }
OPBPMNFlowShape >> renderBasicShape [

	^ super renderBasicShape
		  markerStart: self tailMarker;
		  markerEnd: self headMarker;
		  yourself
]

{ #category : 'hooks' }
OPBPMNFlowShape >> tailMarker [

	| inkColor |
	inkColor := self diagramTheme inkColor.
	self modelElement ifNil: [
			^ (RSShapeFactory polygonWithPoints: (Array with: 0 @ 0))
				  color: inkColor;
				  yourself ].
	self modelElement type = 'Normal' ifTrue: [
			^ (RSShapeFactory polygonWithPoints: (Array with: 0 @ 0))
				  color: inkColor;
				  yourself ].
	self modelElement type = 'Conditional' ifTrue: [
			^ (RSShapeFactory polygonWithPoints: (Array
						    with: 0 @ 20
						    with: 6 @ 10
						    with: 0 @ 0
						    with: -6 @ 10))
				  color: inkColor;
				  yourself ].
	self modelElement type = 'Default' ifTrue: [
			^ (RSShapeFactory polygonWithPoints: (Array
						    with: 6 @ 12
						    with: 6 @ 10
						    with: -6 @ 20
						    with: -6 @ 22))
				  color: inkColor;
				  yourself ]
]

{ #category : 'rendering' }
OPBPMNFlowShape >> updateMarkersFromTheme [

	roassalShape
		markerStart: self tailMarker;
		markerEnd: self headMarker
]

{ #category : 'rendering' }
OPBPMNFlowShape >> updateRenderFromModel [

	self roassalShape markerStart: self tailMarker.
	super updateRenderFromModel
]
