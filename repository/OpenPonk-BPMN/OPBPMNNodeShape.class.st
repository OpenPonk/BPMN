"
I am the base Roassal shape for semantic BPMN nodes. I manage boundary rendering, dynamic icons, and visual updates based on underlying model state.
"
Class {
	#name : 'OPBPMNNodeShape',
	#superclass : 'OPBoundNode',
	#instVars : [
		'icon',
		'borderColor'
	],
	#category : 'OpenPonk-BPMN-DiagramElements',
	#package : 'OpenPonk-BPMN',
	#tag : 'DiagramElements'
}

{ #category : 'reacting' }
OPBPMNNodeShape >> associationCreated: anAssociation [

	"do nothing"
]

{ #category : 'rendering' }
OPBPMNNodeShape >> attachIconShape [
	icon ifNil: [ ^ self ].
	self iconLocation stick: icon on: self roassalShape
]

{ #category : 'accessing' }
OPBPMNNodeShape >> attachedShapes [

	^ super attachedShapes , { icon }
]

{ #category : 'accessing' }
OPBPMNNodeShape >> borderColor [

	^ borderColor
]

{ #category : 'accessing' }
OPBPMNNodeShape >> color [

	^ self stylePropertyNamed: #fillColor ifAbsent: [ self defaultFillColor ]
]

{ #category : 'accessing' }
OPBPMNNodeShape >> color: aColor [

	^ self stylePropertyNamed: #fillColor put: aColor
]

{ #category : 'connecting' }
OPBPMNNodeShape >> createRoassalShape [
	^ self subclassResponsibility 
	
]

{ #category : 'rendering' }
OPBPMNNodeShape >> createTypeIconShape [
	^ OPBPMNRoassalIconFactory emptyIcon
]

{ #category : 'accessing' }
OPBPMNNodeShape >> defaultFillColor [

	^ Color transparent
]

{ #category : 'rendering' }
OPBPMNNodeShape >> iconLocation [
	^ RSLocation new
]

{ #category : 'initialization' }
OPBPMNNodeShape >> initialize [ 
	super initialize.
	borderColor := Color black
]

{ #category : 'removing' }
OPBPMNNodeShape >> removeRender [

	super removeRender.
	icon := nil
]

{ #category : 'rendering' }
OPBPMNNodeShape >> renderBasicShape [

	^ self createRoassalShape model: self
]

{ #category : 'rendering' }
OPBPMNNodeShape >> renderShapeDetails [

	| label |
	label := RSLabeled new.
	label location below.
	label shapeBuilder labelShape color: self diagramTheme textColor.
	roassalShape addInteraction: label.

	icon := OPDiagramTheme use: self diagramTheme during: [ self createTypeIconShape ].
	self canvas add: icon.
	self attachIconShape
]

{ #category : 'accessing' }
OPBPMNNodeShape >> renderedBorderColor [

	^ self diagramTheme adaptStrokeColor: self borderColor
]

{ #category : 'accessing' }
OPBPMNNodeShape >> renderedFillColor [

	^ self diagramTheme adaptFillColor: self color
]

{ #category : 'interactions' }
OPBPMNNodeShape >> selectableInteraction [

	^ OPRSSelectable highlightBorderColorBlue
]

{ #category : 'accessing' }
OPBPMNNodeShape >> strokeColor: aColor [

	borderColor := aColor.
	self isRendered ifTrue: [ self withBaseAppearanceUpdateDo: [ self updateBorderColorFromTheme ] ]
]

{ #category : 'rendering' }
OPBPMNNodeShape >> updateBorderColorFromTheme [

	roassalShape borderColor: self renderedBorderColor
]

{ #category : 'update' }
OPBPMNNodeShape >> updateIcon [

	| newIconComposite |
	icon ifNil: [ ^ self ].
	newIconComposite := OPDiagramTheme use: self diagramTheme during: [ self createTypeIconShape ].
	icon resetChildren.
	newIconComposite children copy do: [ :eachChild | icon add: eachChild ].
	icon adjustToChildren.
	self updateIconPosition.
	icon signalUpdate
]

{ #category : 'rendering' }
OPBPMNNodeShape >> updateIconPosition [
	icon ifNil: [ ^ self ].
	self iconLocation move: icon on: self roassalShape
]

{ #category : 'rendering' }
OPBPMNNodeShape >> updateLabel [

	roassalShape propertyAt: #RSLabeled ifPresent: [ :labelShape | labelShape text: (self modelElement name ifNil: [ '' ]) ]
]

{ #category : 'rendering' }
OPBPMNNodeShape >> updateLabelColorFromTheme [

	roassalShape propertyAt: #RSLabeled ifPresent: [ :labelShape |
			labelShape
				color: self diagramTheme textColor;
				signalUpdate ]
]

{ #category : 'rendering' }
OPBPMNNodeShape >> updateOwnRenderFromTheme [

	roassalShape color: self renderedFillColor.
	self updateBorderColorFromTheme.
	self updateLabelColorFromTheme.
	self updateIcon.
	super updateOwnRenderFromTheme
]

{ #category : 'rendering' }
OPBPMNNodeShape >> updateRenderFromModel [
	self updateLabel.
	self updateIcon.
	super updateRenderFromModel.
	roassalShape signalUpdate
]

{ #category : 'rendering' }
OPBPMNNodeShape >> updateRenderFromSelf [

	self isRendered ifFalse: [ ^ self ].
	self withBaseAppearanceUpdateDo: [ roassalShape color: self renderedFillColor ].
	super updateRenderFromSelf
]
