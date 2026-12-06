"
I render a collapsed BPMN SubProcess, displaying a rounded rectangle with a standard plus marker at the bottom center to indicate hidden internal structure.
"
Class {
	#name : 'OPBPMNCollapsedSubProcessShape',
	#superclass : 'OPBPMNActivityShape',
	#instVars : [
		'subprocessIcon'
	],
	#category : 'OpenPonk-BPMN-DiagramElements',
	#package : 'OpenPonk-BPMN',
	#tag : 'DiagramElements'
}

{ #category : 'rendering' }
OPBPMNCollapsedSubProcessShape >> attachIconShape [
	super attachIconShape.
	subprocessIcon ifNotNil: [
		self subprocessIconLocation stick: subprocessIcon on: self roassalShape ]
]

{ #category : 'accessing' }
OPBPMNCollapsedSubProcessShape >> attachedShapes [

	^ super attachedShapes , { subprocessIcon }
]

{ #category : 'rendering' }
OPBPMNCollapsedSubProcessShape >> createTypeIconShape [
	self modelElement ifNil: [ ^ OPBPMNRoassalIconFactory emptyIcon ].
	^ OPBPMNRoassalIconFactory subProcessMarkerForType: self modelElement type
]

{ #category : 'rendering' }
OPBPMNCollapsedSubProcessShape >> iconLocation [

	^ RSLocation new
		  inner;
		  bottom;
		  center;
		  offset: -18 @ -4;
		  yourself
]

{ #category : 'removing' }
OPBPMNCollapsedSubProcessShape >> removeRender [

	super removeRender.
	subprocessIcon := nil
]

{ #category : 'rendering' }
OPBPMNCollapsedSubProcessShape >> renderShapeDetails [

	subprocessIcon := OPBPMNRoassalIconFactory markerSubProcess.
	self canvas add: subprocessIcon.
	super renderShapeDetails
]

{ #category : 'rendering' }
OPBPMNCollapsedSubProcessShape >> subprocessIconLocation [

	^ RSLocation new
		  inner;
		  bottom;
		  center;
		  offset: 0 @ -4;
		  yourself
]

{ #category : 'rendering' }
OPBPMNCollapsedSubProcessShape >> textOffset [

	^ 0 @ -7
]

{ #category : 'rendering' }
OPBPMNCollapsedSubProcessShape >> updateIconPosition [
	super updateIconPosition.
	subprocessIcon ifNotNil: [
		self subprocessIconLocation move: subprocessIcon on: self roassalShape ]
]
