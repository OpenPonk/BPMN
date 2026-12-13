"
I render a BPMN Intermediate Event as a Roassal shape, drawing the standard double-concentric circles associated with intermediate process triggers.
"
Class {
	#name : 'OPBPMNIntermediateEventShape',
	#superclass : 'OPBPMNEventShape',
	#instVars : [
		'innerCircle'
	],
	#category : 'OpenPonk-BPMN-DiagramElements',
	#package : 'OpenPonk-BPMN',
	#tag : 'DiagramElements'
}

{ #category : 'accessing' }
OPBPMNIntermediateEventShape >> attachedShapes [

	^ super attachedShapes , { innerCircle }
]

{ #category : 'connecting' }
OPBPMNIntermediateEventShape >> createRoassalShape [

	^ RSCircle new
		  size: 44;
		  borderColor: self renderedBorderColor;
		  yourself
]

{ #category : 'rendering' }
OPBPMNIntermediateEventShape >> createTypeIconShape [
	self modelElement ifNil: [ ^ OPBPMNRoassalIconFactory emptyIcon ].
	^ OPBPMNRoassalIconFactory intermediateEventIconForType: self modelElement type
]

{ #category : 'removing' }
OPBPMNIntermediateEventShape >> removeRender [

	super removeRender.
	innerCircle := nil
]

{ #category : 'rendering' }
OPBPMNIntermediateEventShape >> renderShapeDetails [

	| label |
	label := RSLabeled new.
	label location below.
	label shapeBuilder labelShape color: self diagramTheme textColor.
	roassalShape addInteraction: label.

	icon := OPDiagramTheme use: self diagramTheme during: [ self createTypeIconShape ].
	self canvas add: icon.
	self attachIconShape.

	innerCircle := RSCircle new
		               size: 36;
		               borderColor: self renderedBorderColor;
		               color: Color transparent;
		               yourself.
	self canvas add: innerCircle.
	RSLocation new stick: innerCircle on: self roassalShape
]

{ #category : 'rendering' }
OPBPMNIntermediateEventShape >> updateBorderColorFromTheme [

	super updateBorderColorFromTheme.
	innerCircle ifNotNil: [
			innerCircle
				borderColor: self renderedBorderColor;
				signalUpdate ]
]
