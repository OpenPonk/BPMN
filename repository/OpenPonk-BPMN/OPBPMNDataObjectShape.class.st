"
I render a BPMN Data Object as a Roassal bound node, displaying the standard page icon with a folded top-right corner.
"
Class {
	#name : 'OPBPMNDataObjectShape',
	#superclass : 'OPBPMNNodeShape',
	#instVars : [
		'labeled'
	],
	#category : 'OpenPonk-BPMN-DiagramElements',
	#package : 'OpenPonk-BPMN',
	#tag : 'DiagramElements'
}

{ #category : 'connecting' }
OPBPMNDataObjectShape >> createRoassalShape [

	| composite boundingBox |
	composite := RSComposite new.
	boundingBox := RSBox new
		               width: 55;
		               height: 55;
		               border: (RSBorder new
				                width: 1;
				                color: Color transparent);
		               color: Color transparent.
	composite add: boundingBox.
	composite adjustToChildren.
	^ composite
]

{ #category : 'rendering' }
OPBPMNDataObjectShape >> createTypeIconShape [
	self modelElement ifNil: [
		^ OPBPMNRoassalIconFactory
			dataObjectIconForType: OPBPMNNodeType DataObject
			fillColor: self color
			borderColor: borderColor ].
	^ OPBPMNRoassalIconFactory
		dataObjectIconForType: self modelElement type
		fillColor: self color
		borderColor: borderColor
]

{ #category : 'initialization' }
OPBPMNDataObjectShape >> initialize [

	super initialize.
	borderColor := Color transparent
]

{ #category : 'testing' }
OPBPMNDataObjectShape >> isSecondaryLayoutShape [
	^ true
]

{ #category : 'removing' }
OPBPMNDataObjectShape >> removeRender [

	super removeRender.
	labeled := nil
]

{ #category : 'rendering' }
OPBPMNDataObjectShape >> renderShapeDetails [
	labeled := OPRSLabeled new.
	labeled color: Color black.
	labeled shapeBuilder wrapStrategy: RSWrapStrategy new.
	labeled location below.
	labeled text: ''.
	roassalShape @ labeled.

	icon := self createTypeIconShape.
	self canvas add: icon.
	self attachIconShape
]

{ #category : 'accessing' }
OPBPMNDataObjectShape >> strokeColor: aColor [

	super strokeColor: aColor.
	self isRendered ifTrue: [ self updateIcon ]
]

{ #category : 'rendering' }
OPBPMNDataObjectShape >> updateLabel [

	labeled ifNotNil: [ labeled text: (self modelElement name ifNil: [ '' ]) ]
]

{ #category : 'rendering' }
OPBPMNDataObjectShape >> updateRenderFromSelf [

	super updateRenderFromSelf.
	self isRendered ifTrue: [ self updateIcon ]
]
