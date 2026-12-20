"
I render a BPMN Pool as a complex Roassal bound node. I manage the vertical pool name area and the dynamic layout of horizontal lanes.
"
Class {
	#name : 'OPBPMNPoolShape',
	#superclass : 'OPBoundNode',
	#instVars : [
		'topBox',
		'bottomBox',
		'nameLabel',
		'nameAreaSeparator',
		'lastRectangle',
		'isAdjustingExtent',
		'isRemovingRender'
	],
	#category : 'OpenPonk-BPMN-DiagramElements',
	#package : 'OpenPonk-BPMN',
	#tag : 'DiagramElements'
}

{ #category : 'constants' }
OPBPMNPoolShape class >> minimumHeight [
	^ 50
]

{ #category : 'layout' }
OPBPMNPoolShape >> adaptBoundsToInnerBounds: anInnerRectangle [
	"Resizes pool shape to encompass inner nodes or lanes, accounting for pool header width."

	| poolShape poolLeft poolRight poolTop poolBottom poolRectangle |
	poolShape := self roassalShape.
	self innerNodeElements ifEmpty: [
			poolShape extent: 650 @ 200.
			^ self ].
	self hasLanes
		ifTrue: [
				poolLeft := anInnerRectangle left - self nameAreaWidth.
				poolRight := anInnerRectangle right.
				poolTop := anInnerRectangle top.
				poolBottom := anInnerRectangle bottom ]
		ifFalse: [
				poolLeft := anInnerRectangle left - (self nameAreaWidth + 30).
				poolRight := anInnerRectangle right + 40.
				poolTop := anInnerRectangle top - 40.
				poolBottom := anInnerRectangle bottom + 45 ].
	poolRectangle := Rectangle
		                 left: poolLeft
		                 right: poolRight
		                 top: poolTop
		                 bottom: poolBottom.
	isAdjustingExtent := true.
	[
		poolShape
			translateTo: poolRectangle center;
			extent: poolRectangle extent.
		self lastRectangle: poolRectangle.
		self updateNameArea ] ensure: [ isAdjustingExtent := false ].
	self hasLanes ifTrue: [ self relocateLanesDisplacingElements: false ]
]

{ #category : 'interactions' }
OPBPMNPoolShape >> addSelectionDraggableInteraction [

	roassalShape @ (OPRSSelectionDraggable thatAlsoDragsShapesProvidedByBlock: [ self innerDraggableRoassalShapes ])
]

{ #category : 'geometry' }
OPBPMNPoolShape >> adjustExtentToLaneElements: aLaneCollection [
	"Adjusts pool extent and position to fit aLaneCollection without triggering interactive resize."

	| currentShape targetHeight heightDelta currentPosition targetRectangle newPosition newExtent |
	roassalShape ifNil: [ ^ self ].
	aLaneCollection ifEmpty: [ ^ self ].
	currentShape := self roassalShape.
	targetHeight := (aLaneCollection sumNumbers: [ :eachLane | eachLane laneHeight ]) asInteger.
	targetHeight := targetHeight max: self minimumHeight.
	heightDelta := targetHeight - currentShape height.
	heightDelta abs > 0.5 ifTrue: [
			currentPosition := currentShape position.
			newPosition := currentPosition x @ (currentPosition y + (heightDelta / 2)).
			newExtent := currentShape width @ targetHeight.
			targetRectangle := Rectangle origin: newPosition x - (newExtent x / 2) @ (newPosition y - (newExtent y / 2)) extent: newExtent.
			self lastRectangle: targetRectangle.
			isAdjustingExtent := true.
			[
				currentShape extent: newExtent.
				currentShape translateTo: newPosition.
				self updateNameArea ] ensure: [ isAdjustingExtent := false ].
			bounds ifNotNil: [ self bounds: (OPNodeBounds withPosition: targetRectangle floatCenter extent: targetRectangle extent) ] ].
	self relocateLanes: aLaneCollection displacingElements: true
]

{ #category : 'geometry' }
OPBPMNPoolShape >> adjustExtentToLanes [
	"Adjusts pool extent and position to fit its rendered lanes without triggering interactive resize."

	self adjustExtentToLaneElements: self laneShapes
]

{ #category : 'private' }
OPBPMNPoolShape >> adoptOwnedElementsIntoLane: aLaneShape [
	| laneModel elementsToAdopt |
	laneModel := aLaneShape modelElement.
	laneModel ifNil: [ ^ self ].
	elementsToAdopt := self ownedElements select: [ :eachElement |
		(eachElement isKindOf: OPBPMNLaneShape) not and: [
			eachElement modelElement isNotNil and: [
				eachElement modelElement owner == laneModel ] ] ].
	elementsToAdopt copy do: [ :eachElement |
		eachElement owningElement: aLaneShape ]
]

{ #category : 'reacting' }
OPBPMNPoolShape >> associationCreated: anAssociation [

	"do nothing"
]

{ #category : 'accessing' }
OPBPMNPoolShape >> attachedShapes [

	^ super attachedShapes , {
		  topBox.
		  bottomBox.
		  nameLabel.
		  nameAreaSeparator }
]

{ #category : 'accessing' }
OPBPMNPoolShape >> borderColor [

	^ roassalShape ifNotNil: [ :activeShape | activeShape borderColor ] ifNil: [ self diagramTheme inkColor ]
]

{ #category : 'geometry' }
OPBPMNPoolShape >> collectDisplacedLinesFor: aDeltasByShapeDictionary [

	| translatedLines pendingShapes |
	translatedLines := IdentityDictionary new.
	pendingShapes := OrderedCollection withAll: aDeltasByShapeDictionary keys.
	[ pendingShapes isNotEmpty ] whileTrue: [
			| currentShape |
			currentShape := pendingShapes removeFirst.
			currentShape connectedLines do: [ :eachLine |
					self
						recordDisplacedLine: eachLine
						using: aDeltasByShapeDictionary
						into: translatedLines
						pendingShapes: pendingShapes ] ].
	^ translatedLines
]

{ #category : 'accessing' }
OPBPMNPoolShape >> directNodeRoassalShapes [
	"Answers roassal shapes of direct children: lane shapes if partitioned, or positionable child shapes."
	^ self hasLanes
		ifTrue: [ (self laneShapes collect: [ :eachLane | eachLane roassalShape ]) asGroup ]
		ifFalse: [ super directNodeRoassalShapes ]
]

{ #category : 'geometry' }
OPBPMNPoolShape >> handlePositionChanged [
	"Handles position changes from Roassal. Differentiates between translation (Move) and boundary deformation (Resize)."

	| currentRectangle |
	roassalShape ifNil: [ ^ self ].
	isAdjustingExtent ifTrue: [ ^ self ].
	currentRectangle := roassalShape encompassingRectangle.
	(self lastRectangle isNotNil and: [ (self lastRectangle extent closeTo: currentRectangle extent) not ])
		ifTrue: [ self resizeToRectangle: currentRectangle ]
		ifFalse: [
				self lastRectangle: currentRectangle.
				self relocateLanesDisplacingElements: false ]
]

{ #category : 'testing' }
OPBPMNPoolShape >> hasLanes [
	"Answers whether this pool contains any lane diagram elements."
	^ self laneElements isNotEmpty
]

{ #category : 'initialization' }
OPBPMNPoolShape >> initialize [

	super initialize.
	isAdjustingExtent := false.
	isRemovingRender := false
]

{ #category : 'accessing' }
OPBPMNPoolShape >> innerDraggableRoassalShapes [
	| draggableGroup |
	draggableGroup := RSGroup new.
	self hasLanes ifTrue: [
		self laneShapes do: [ :eachLaneShape |
			eachLaneShape isRendered ifTrue: [
				draggableGroup addAll: eachLaneShape innerDraggableRoassalShapes ] ] ].
	draggableGroup addAll: super innerDraggableRoassalShapes.
	^ draggableGroup asSet asGroup
]

{ #category : 'accessing' }
OPBPMNPoolShape >> innerNodeElements [
	"Answers direct children: lane elements if partitioned, or direct positionable node elements otherwise."
	^ self hasLanes
		ifTrue: [ self laneElements ]
		ifFalse: [ super innerNodeElements ]
]

{ #category : 'testing' }
OPBPMNPoolShape >> isContainer [
	^ true
]

{ #category : 'testing' }
OPBPMNPoolShape >> isRemovingRender [

	^ isRemovingRender
]

{ #category : 'accessing' }
OPBPMNPoolShape >> laneElements [
	"Answers all lane diagram elements owned by this pool in model order if model is present, or in owned order."
	| lanes |
	lanes := (self ownedElements select: [ :eachElement |
		eachElement isKindOf: OPBPMNLaneShape ]) asOrderedCollection.
	(self modelElement isNotNil and: [ self modelElement respondsTo: #lanes ]) ifTrue: [
		| orderedLanes |
		orderedLanes := self modelElement lanes
			collect: [ :eachLaneModel |
				lanes detect: [ :eachLaneShape | eachLaneShape modelElement == eachLaneModel ] ifNone: [ nil ] ]
			thenSelect: [ :each | each isNotNil ].
		orderedLanes ifNotEmpty: [ ^ orderedLanes ] ].
	^ lanes
]

{ #category : 'accessing' }
OPBPMNPoolShape >> laneShapes [
	"Answers all rendered lane diagram elements owned by this pool."
	^ self laneElements select: [ :eachLane | eachLane isRendered ]
]

{ #category : 'accessing' }
OPBPMNPoolShape >> lastRectangle [
	"Answers the last known encompassing rectangle of this pool."
	^ lastRectangle ifNil: [
		roassalShape ifNotNil: [ lastRectangle := roassalShape encompassingRectangle copy ] ]
]

{ #category : 'accessing' }
OPBPMNPoolShape >> lastRectangle: aRectangle [
	"Sets the last known encompassing rectangle of this pool."
	lastRectangle := aRectangle copy
]

{ #category : 'layouting' }
OPBPMNPoolShape >> layoutLanes [
	"Positions and resizes all contained lane shapes according to their individual lane heights and updates lastRectangle."
	self relocateLanes.
	roassalShape ifNotNil: [ self lastRectangle: roassalShape encompassingRectangle ]
]

{ #category : 'constants' }
OPBPMNPoolShape >> minimumHeight [
	^ self laneShapes
		ifEmpty: [ self class minimumHeight ]
		ifNotEmpty: [ :lanes | lanes anyOne minimumHeight ]
]

{ #category : 'constants' }
OPBPMNPoolShape >> nameAreaWidth [

	^ 30
]

{ #category : 'accessing' }
OPBPMNPoolShape >> nameLabel [
	^ nameLabel
]

{ #category : 'rendering' }
OPBPMNPoolShape >> ownedElement: aDiagramElement renderedIn: aCanvas [

	super ownedElement: aDiagramElement renderedIn: aCanvas.
	(aDiagramElement isKindOf: OPBPMNLaneShape) ifFalse: [ ^ self ].
	self adjustExtentToLaneElements: self laneElements.
	self adoptOwnedElementsIntoLane: aDiagramElement
]

{ #category : 'rendering' }
OPBPMNPoolShape >> ownedElementRemovedRender: aDiagramElement [
	super ownedElementRemovedRender: aDiagramElement.
	self isRemovingRender ifTrue: [ ^ self ].
	(aDiagramElement isKindOf: OPBPMNLaneShape) ifTrue: [
		self adjustExtentToLanes ]
]

{ #category : 'geometry' }
OPBPMNPoolShape >> recordDisplacedLine: aLine using: aDeltasByShapeDictionary into: aTranslatedLines pendingShapes: aPendingShapes [

	| fromDelta toDelta |
	(aTranslatedLines includesKey: aLine) ifTrue: [ ^ self ].
	fromDelta := aDeltasByShapeDictionary at: aLine from ifAbsent: [ nil ].
	toDelta := aDeltasByShapeDictionary at: aLine to ifAbsent: [ nil ].
	(fromDelta isNotNil and: [ toDelta isNotNil and: [ fromDelta closeTo: toDelta ] ]) ifFalse: [ ^ self ].
	aTranslatedLines at: aLine put: fromDelta.
	(OPRSEdgeEndpointAnchor attachedAnchorsOn: aLine) do: [ :eachAnchor |
			| anchorShape |
			anchorShape := eachAnchor anchorShape.
			aDeltasByShapeDictionary at: anchorShape put: fromDelta.
			aPendingShapes add: anchorShape ]
]

{ #category : 'geometry' }
OPBPMNPoolShape >> recordDisplacedShapesOf: aLaneShape delta: aDeltaPoint in: aDeltasByShapeDictionary [

	aDeltasByShapeDictionary at: aLaneShape roassalShape put: aDeltaPoint.
	aLaneShape containedRenderedNodeElements do: [ :eachNodeElement |
		aDeltasByShapeDictionary at: eachNodeElement roassalShape put: aDeltaPoint ]
]

{ #category : 'geometry' }
OPBPMNPoolShape >> relocateLanes [
	self relocateLanesDisplacingElements: true
]

{ #category : 'geometry' }
OPBPMNPoolShape >> relocateLanes: aLaneCollection displacingElements: aBoolean [

	| poolShape poolLeft poolTop poolInnerWidth currentY deltasByShape |
	aLaneCollection ifEmpty: [ ^ self ].
	poolShape := self roassalShape.
	poolLeft := poolShape position x - (poolShape width / 2).
	poolTop := poolShape position y - (poolShape height / 2).
	poolInnerWidth := (poolShape width - self nameAreaWidth) asInteger.
	currentY := poolTop.
	deltasByShape := IdentityDictionary new.

	aLaneCollection do: [ :eachLane |
			| currentHeight |
			currentHeight := eachLane laneHeight asInteger.
			eachLane isRendered ifTrue: [
					| laneCenterX laneCenterY eachShape oldOrigin newOrigin deltaY |
					eachShape := eachLane roassalShape.
					oldOrigin := eachShape position x - (eachShape width / 2) @ (eachShape position y - (eachShape height / 2)).
					laneCenterX := poolLeft + self nameAreaWidth + (poolInnerWidth / 2).
					laneCenterY := currentY + (currentHeight / 2).
					eachShape
						extent: poolInnerWidth @ currentHeight;
						translateTo: laneCenterX @ laneCenterY.
					eachLane updatePosition.
					newOrigin := laneCenterX - (poolInnerWidth / 2) @ (laneCenterY - (currentHeight / 2)).
					deltaY := newOrigin y - oldOrigin y.
					(aBoolean and: [ (deltaY closeTo: 0) not ]) ifTrue: [
							| deltaPoint |
							deltaPoint := 0 @ deltaY.
							eachLane translateContainedElementsPositionsBy: deltaPoint.
							self recordDisplacedShapesOf: eachLane delta: deltaPoint in: deltasByShape ] ].
			currentY := currentY + currentHeight ].
	deltasByShape ifNotEmpty: [ self translateWaypointsForDisplacedShapes: deltasByShape ].
	poolShape signalUpdate
]

{ #category : 'geometry' }
OPBPMNPoolShape >> relocateLanesDisplacingElements: aBoolean [

	self relocateLanes: self laneShapes displacingElements: aBoolean
]

{ #category : 'removing' }
OPBPMNPoolShape >> removeRender [

	self roassalShape ifNotNil: [ :shape | shape announcer unsubscribe: self ].
	nameLabel ifNotNil: [ :label | label announcer unsubscribe: self ].
	isRemovingRender := true.
	[ super removeRender ] ensure: [ isRemovingRender := false ].
	topBox := nil.
	bottomBox := nil.
	nameLabel := nil.
	nameAreaSeparator := nil.
	lastRectangle := nil
]

{ #category : 'rendering' }
OPBPMNPoolShape >> renderBasicShape [

	^ RSBox new
		  width: 650;
		  height: 200;
		  color: Color transparent;
		  borderColor: self diagramTheme inkColor
]

{ #category : 'rendering' }
OPBPMNPoolShape >> renderNameArea [

	self renderNameAreaLabel.
	self renderNameAreaInvisibleBoxes.
	self renderNameAreaSeparator
]

{ #category : 'rendering' }
OPBPMNPoolShape >> renderNameAreaInvisibleBoxes [
	topBox := RSBox new
		borderColor: Color transparent;
		width: 0;
		height: 0;
		model: self.
	bottomBox := topBox copy model: self.
	self canvas
		add: topBox;
		add: bottomBox.
	self updateNameArea
]

{ #category : 'rendering' }
OPBPMNPoolShape >> renderNameAreaLabel [

	nameLabel := RSLabel new
		             color: self diagramTheme textColor;
		             model: self;
		             rotateByDegrees: -90;
		             text: (self modelElement ifNotNil: [ :element | element name ifNil: [ 'Pool' ] ] ifNil: [ 'Pool' ]);
		             yourself.
	self canvas add: nameLabel.
	self addEventForwardingFrom: nameLabel to: self roassalShape.
	self roassalShape when: RSPositionChangedEvent do: [ self updateNameArea ] for: self.
	self roassalShape when: RSExtentChangedEvent do: [ self updateNameArea ] for: self.
	nameLabel when: RSExtentChangedEvent do: [ self updateNameArea ] for: self
]

{ #category : 'rendering' }
OPBPMNPoolShape >> renderNameAreaSeparator [

	nameAreaSeparator := RSLine new
		                     width: 1;
		                     color: self diagramTheme inkColor;
		                     model: self;
		                     from: topBox;
		                     to: bottomBox.

	roassalShape canvas add: nameAreaSeparator
]

{ #category : 'rendering' }
OPBPMNPoolShape >> renderShapeDetails [
	super renderShapeDetails.
	self renderNameArea.
	self roassalShape
		when: RSPositionChangedEvent
		do: [ self handlePositionChanged ]
		for: self
]

{ #category : 'geometry' }
OPBPMNPoolShape >> resizeToRectangle: aRectangle [

	| oldRectangle deltaTop deltaBottom lanes effectiveTop effectiveBottom effectiveRectangle isTopDrag isBottomDrag |
	oldRectangle := self lastRectangle.
	oldRectangle ifNil: [ ^ self ].
	effectiveTop := aRectangle top.
	effectiveBottom := aRectangle bottom.
	lanes := self laneShapes.
	(oldRectangle height closeTo: aRectangle height) ifFalse: [
			deltaTop := aRectangle top - oldRectangle top.
			deltaBottom := aRectangle bottom - oldRectangle bottom.
			isTopDrag := (oldRectangle bottom closeTo: aRectangle bottom precision: 1.0) and: [ deltaTop abs > 0.5 ].
			isBottomDrag := (oldRectangle top closeTo: aRectangle top precision: 1.0) and: [ deltaBottom abs > 0.5 ].
			lanes ifNotEmpty: [
					isTopDrag ifTrue: [
							| currentFirstHeight minHeight maxShrinkTop actualDeltaTop |
							currentFirstHeight := lanes first laneHeight.
							minHeight := lanes first minimumHeight.
							maxShrinkTop := currentFirstHeight - minHeight max: 0.
							actualDeltaTop := deltaTop min: maxShrinkTop.
							lanes first laneHeight: currentFirstHeight - actualDeltaTop.
							effectiveTop := oldRectangle top + actualDeltaTop ].
					isBottomDrag ifTrue: [
							| currentLastHeight minHeight maxShrinkBottom actualDeltaBottom |
							currentLastHeight := lanes last laneHeight.
							minHeight := lanes last minimumHeight.
							maxShrinkBottom := currentLastHeight - minHeight max: 0.
							actualDeltaBottom := deltaBottom max: maxShrinkBottom negated.
							lanes last laneHeight: currentLastHeight + actualDeltaBottom.
							effectiveBottom := oldRectangle bottom + actualDeltaBottom ].
					(isTopDrag not and: [ isBottomDrag not ]) ifTrue: [
							| totalCurrentHeight scale |
							totalCurrentHeight := lanes sumNumbers: #laneHeight.
							scale := totalCurrentHeight isZero
								         ifTrue: [ 1 ]
								         ifFalse: [ aRectangle height / totalCurrentHeight ].
							lanes do: [ :eachLane | eachLane laneHeight: (eachLane laneHeight * scale max: eachLane minimumHeight) ] ] ] ].
	effectiveRectangle := Rectangle
		                      left: aRectangle left
		                      right: aRectangle right
		                      top: effectiveTop
		                      bottom: effectiveBottom.
	self lastRectangle: effectiveRectangle.
	roassalShape ifNotNil: [
			isAdjustingExtent := true.
			[
				(roassalShape extent closeTo: effectiveRectangle extent) ifFalse: [ roassalShape extent: effectiveRectangle extent ].
				(roassalShape position closeTo: effectiveRectangle floatCenter) ifFalse: [
					roassalShape translateTo: effectiveRectangle floatCenter ].
				self updateNameArea.
				self relocateLanesDisplacingElements: false ] ensure: [ isAdjustingExtent := false ] ].
	bounds ifNotNil: [ self bounds: (OPNodeBounds withPosition: effectiveRectangle floatCenter extent: effectiveRectangle extent) ]
]

{ #category : 'interactions' }
OPBPMNPoolShape >> selectableInteraction [

	^ OPRSSelectable highlightBorderColorBlue
]

{ #category : 'interactions' }
OPBPMNPoolShape >> shouldBeResizableByUser [

	^ true
]

{ #category : 'accessing' }
OPBPMNPoolShape >> strokeColor: aColor [

	| adaptedColor |
	self isRendered ifFalse: [ ^ self ].
	adaptedColor := self diagramTheme adaptStrokeColor: aColor.
	roassalShape borderColor: adaptedColor.
	nameAreaSeparator ifNotNil: [ :separator | separator color: adaptedColor ]
]

{ #category : 'geometry' }
OPBPMNPoolShape >> translateWaypointsForDisplacedShapes: aDeltasByShapeDictionary [

	(self collectDisplacedLinesFor: aDeltasByShapeDictionary) keysAndValuesDo: [ :eachLine :eachDelta |
			((eachLine model isKindOf: OPEdge) and: [ eachLine innerControlPoints isNotEmpty ]) ifTrue: [
					| edgeElement newInnerPoints |
					edgeElement := eachLine model.
					newInnerPoints := eachLine innerControlPoints collect: [ :eachPoint | eachPoint + eachDelta ].
					edgeElement innerWaypoints: newInnerPoints.
					edgeElement updateRenderFromSelf ] ]
]

{ #category : 'updating' }
OPBPMNPoolShape >> updateNameArea [
	roassalShape ifNil: [ ^ self ].
	topBox ifNotNil: [ :box |
		RSLocation new innerX; left; top; offset: self nameAreaWidth @ 0; move: box on: roassalShape ].
	bottomBox ifNotNil: [ :box |
		RSLocation new innerX; left; bottom; offset: self nameAreaWidth @ 0; move: box on: roassalShape ].
	nameLabel ifNotNil: [ :label |
		RSLocation new inner; left; middle; offset: (self nameAreaWidth - label textExtents height / 2) asInteger @ 0; move: label on: roassalShape ].
	nameAreaSeparator ifNotNil: [ :separator |
		separator from: topBox; to: bottomBox; signalUpdate ]
]

{ #category : 'roassal' }
OPBPMNPoolShape >> updateRenderFromBounds [
	"Updates visual render from bounds value object, adapting lane heights if bounds extent changed."

	| targetRectangle |
	bounds ifNil: [ ^ self ].
	roassalShape ifNil: [ ^ self ].
	targetRectangle := Rectangle origin: bounds origin extent: bounds extent.
	(self lastRectangle isNotNil and: [ (self lastRectangle extent closeTo: targetRectangle extent) not ])
		ifTrue: [ self resizeToRectangle: targetRectangle ]
		ifFalse: [
				self isResizableByUser ifTrue: [ roassalShape extent: bounds extent ].
				self isPositionableByUser ifTrue: [ roassalShape translateTo: bounds position ].
				self lastRectangle: targetRectangle.
				self relocateLanesDisplacingElements: false ]
]

{ #category : 'rendering' }
OPBPMNPoolShape >> updateRenderFromModel [
	nameLabel ifNotNil: [ :label |
		label text: (self modelElement ifNotNil: [ :aModelElement | aModelElement name ifNil: [ '' ] ] ifNil: [ '' ]) ].
	super updateRenderFromModel.
	self isRendered ifTrue: [ self adjustExtentToLanes ].
	roassalShape ifNotNil: [ :shape | shape signalUpdate ]
]

{ #category : 'rendering' }
OPBPMNPoolShape >> updateRenderFromTheme [

	| inkColor |
	self isRendered ifFalse: [ ^ self ].
	inkColor := self diagramTheme inkColor.
	roassalShape borderColor: inkColor.
	nameAreaSeparator ifNotNil: [ :separator |
			separator
				color: inkColor;
				signalUpdate ].
	nameLabel ifNotNil: [ :label |
			label
				color: self diagramTheme textColor;
				signalUpdate ].
	super updateRenderFromTheme.
	roassalShape signalUpdate
]
