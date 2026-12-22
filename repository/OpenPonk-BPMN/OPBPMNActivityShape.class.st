"
I render a BPMN Activity (such as a Task) as a Roassal bound node, typically drawing a rounded rectangle with dynamic borders and inner markers.
"
Class {
	#name : 'OPBPMNActivityShape',
	#superclass : 'OPBPMNNodeShape',
	#instVars : [
		'border',
		'labeled'
	],
	#category : 'OpenPonk-BPMN-DiagramElements',
	#package : 'OpenPonk-BPMN',
	#tag : 'DiagramElements'
}

{ #category : 'connecting' }
OPBPMNActivityShape >> createBorder [

	self modelElement
		ifNil: [
				border := RSBorder new
					          width: 1;
					          color: self renderedBorderColor ]
		ifNotNil: [
				border width: (self modelElement isCallActivity
						 ifTrue: [ 5 ]
						 ifFalse: [ 1 ]) ]
]

{ #category : 'connecting' }
OPBPMNActivityShape >> createRoassalShape [

	border color: self renderedBorderColor.
	^ RSBox new
		  extent: 110 @ 70;
		  border: border;
		  cornerRadius: 10;
		  yourself
]

{ #category : 'rendering' }
OPBPMNActivityShape >> createTypeIconShape [
	self modelElement ifNil: [ ^ OPBPMNRoassalIconFactory emptyIcon ].
	^ OPBPMNRoassalIconFactory activityIconForType: self modelElement type
]

{ #category : 'accessing' }
OPBPMNActivityShape >> defaultFillColor [

	^ Color fromHexString: 'f2f2f2'
]

{ #category : 'rendering' }
OPBPMNActivityShape >> iconLocation [

	^ RSLocation new
		  inner;
		  top;
		  left;
		  offset: 6 @ 5;
		  yourself
]

{ #category : 'initialization' }
OPBPMNActivityShape >> initialize [

	super initialize.
	self createBorder
]

{ #category : 'removing' }
OPBPMNActivityShape >> removeRender [
	super removeRender.
	labeled := nil
]

{ #category : 'rendering' }
OPBPMNActivityShape >> renderShapeDetails [

	labeled := OPRSLabeled new.
	labeled color: self diagramTheme textColor.
	labeled shapeBuilder wrapStrategy: (RSWrapStrategy new wrapMaxWidth: self wrapMaxWidth).
	labeled location
		inner;
		center;
		middle;
		offset: self textOffset.
	labeled text: ''.
	roassalShape @ labeled.

	icon := OPDiagramTheme use: self diagramTheme during: [ self createTypeIconShape ].
	self canvas add: icon.
	self attachIconShape
]

{ #category : 'rendering' }
OPBPMNActivityShape >> textOffset [

	(self modelElement isNotNil and: [ self modelElement type ~= OPBPMNNodeType None ]) ifTrue: [ ^ 0 @ 6 ].
	^ 0 @ 0
]

{ #category : 'rendering' }
OPBPMNActivityShape >> textPadding [

	^ 5
]

{ #category : 'rendering' }
OPBPMNActivityShape >> updateBorderColorFromTheme [

	border ifNotNil: [ border color: self renderedBorderColor ].
	super updateBorderColorFromTheme
]

{ #category : 'rendering' }
OPBPMNActivityShape >> updateLabel [

	labeled ifNotNil: [
			labeled location offset: self textOffset.
			labeled
				wrapMaxWidth: self wrapMaxWidth;
				text: (self modelElement name ifNil: [ '' ]) ]
]

{ #category : 'rendering' }
OPBPMNActivityShape >> updateLabelColorFromTheme [

	labeled ifNotNil: [ labeled color: self diagramTheme textColor ]
]

{ #category : 'rendering' }
OPBPMNActivityShape >> updateRenderFromModel [

	self withBaseAppearanceUpdateDo: [ self createBorder ].
	super updateRenderFromModel
]

{ #category : 'rendering' }
OPBPMNActivityShape >> wrapMaxWidth [

	^ self width - (self textPadding * 2) max: 20
]
