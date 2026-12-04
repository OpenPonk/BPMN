"
I am a specialized graph layouter for BPMN diagrams, applying automated spatial arrangements specifically tailored for pools, lanes, nodes, and sequence flows.
"
Class {
	#name : 'OPBPMNLayouter',
	#superclass : 'OPHierarchicalNodesAndEdgesLayouter',
	#instVars : [
		'activeSnapshot'
	],
	#category : 'OpenPonk-BPMN-Plugin',
	#package : 'OpenPonk-BPMN',
	#tag : 'Plugin'
}

{ #category : 'accessing' }
OPBPMNLayouter class >> supportedLayoutCommands [
	"Answers layout commands supported by the BPMN diagram toolbar."

	^ {
		OPBPMNLayoutCommand.
		OPDominanceTreeLayoutCommand.
		OPGridLayoutCommand.
		OPSugiyamaLayoutCommand.
		OPTreeLayoutCommand }
]

{ #category : 'accessing' }
OPBPMNLayouter >> allEdges [
	"Answers all relationship shapes rendered in the diagram."

	| relationshipControllers |
	relationshipControllers := diagramController controllers select: [ :eachController |
		eachController isKindOf: OPBPMNEdgeController ].
	^ (relationshipControllers collect: #roassalShape thenSelect: #isNotNil) asGroup
]

{ #category : 'accessing' }
OPBPMNLayouter >> allNodes [
	"Answers all rendered bound node shapes on canvas as an RSGroup for undo snapshotting."

	^ self allRenderedNodeShapes
]

{ #category : 'userinterface' }
OPBPMNLayouter >> applyLayout: aTwoArgBlock [

	| allTargetNodes snapshot activeContainers topLevelBoxes topLevelEdges |
	activeSnapshot ifNotNil: [
			topLevelBoxes := self topLevelNodeShapes.
			topLevelEdges := self topLevelEdgesFor: topLevelBoxes.
			aTwoArgBlock value: topLevelBoxes value: topLevelEdges.
			^ self finalizeLayoutWithSnapshot: activeSnapshot ].
	allTargetNodes := self allRenderedNodeShapes.
	snapshot := OPDiagramGeometrySnapshot onNodes: allTargetNodes.
	activeSnapshot := snapshot.
	activeContainers := self containerElementsBottomUp.
	[
		self layoutContainersHierarchically: activeContainers.
		topLevelBoxes := self topLevelNodeShapes.
		topLevelEdges := self topLevelEdgesFor: topLevelBoxes.
		aTwoArgBlock value: topLevelBoxes value: topLevelEdges.
		self finalizeLayoutWithSnapshot: snapshot ] ensure: [
			self unsubscribeContainers: activeContainers.
			activeSnapshot := nil ]
]

{ #category : 'accessing' }
OPBPMNLayouter >> containerElementsBottomUp [
	"Answers all active container diagram elements in diagram, excluding swimlanes which are laid out globally by their owning pool."
	^ (super containerElementsBottomUp reject: [ :eachElement |
		eachElement isKindOf: OPBPMNLaneShape ]) asArray
]

{ #category : 'layouts' }
OPBPMNLayouter >> defaultLayout [
	"Applies the default hierarchical process layout to pools and contained semantic nodes."

	self applyLayout: [ :boxes :edges |
			(boxes anySatisfy: [ :eachShape | eachShape model isKindOf: OPBPMNPoolShape ])
				ifTrue: [
						RSVerticalLineLayout new
							gapSize: 60;
							on: boxes ]
				ifFalse: [ self layoutPoolContent: nil shapes: boxes edges: edges ] ]
]

{ #category : 'private' }
OPBPMNLayouter >> directShapeIn: aCollectionOfShapes forController: aNodeController [
	"Answers the roassal shape in the given shape collection for a node controller by delegating to its diagram element."
	aNodeController ifNil: [ ^ nil ].
	^ self directShapeIn: aCollectionOfShapes forDiagramElement: aNodeController diagramElement
]

{ #category : 'private' }
OPBPMNLayouter >> directShapeIn: aCollectionOfShapes forDiagramElement: aDiagramElement [
	"Answers the roassal shape in the given shape collection that corresponds to the given diagram element or its enclosing container."
	| currentElement rootDiagram |
	aDiagramElement ifNil: [ ^ nil ].
	(aCollectionOfShapes includes: aDiagramElement roassalShape) ifTrue: [
		^ aDiagramElement roassalShape ].
	rootDiagram := diagramController diagramElement.
	currentElement := aDiagramElement owningElement.
	[ currentElement isNotNil and: [ currentElement isContainer and: [ currentElement ~~ rootDiagram ] ] ] whileTrue: [
		(aCollectionOfShapes includes: currentElement roassalShape) ifTrue: [
			^ currentElement roassalShape ].
		currentElement := currentElement owningElement ].
	^ nil
]

{ #category : 'private' }
OPBPMNLayouter >> finalizeLayoutWithSnapshot: aSnapshot [

	| commands |
	self unsubscribeContainers: self containerElementsBottomUp.
	commands := aSnapshot deltaCommands.
	self executeLayoutCommands: commands.
	self updateCanvas
]

{ #category : 'processing' }
OPBPMNLayouter >> layoutHorizontalFlowShapes: aCollectionOfFlowShapes edges: aCollectionOfLayoutEdges [
	"Assigns horizontal ranks and positions flow shapes from left to right along sequence flow edges."

	| ranks maxRank nodesByRank currentX horizontalGap verticalGap |
	ranks := Dictionary new.
	aCollectionOfFlowShapes do: [ :eachShape | ranks at: eachShape put: 0 ].
	aCollectionOfFlowShapes size timesRepeat: [
			aCollectionOfLayoutEdges do: [ :eachEdge |
					| sourceRank targetRank |
					sourceRank := ranks at: eachEdge key.
					targetRank := ranks at: eachEdge value.
					targetRank < (sourceRank + 1) ifTrue: [ ranks at: eachEdge value put: sourceRank + 1 ] ] ].
	maxRank := ranks values ifEmpty: [ 0 ] ifNotEmpty: [ :valuesCollection | valuesCollection max ].
	nodesByRank := Dictionary new.
	0 to: maxRank do: [ :eachRank | nodesByRank at: eachRank put: OrderedCollection new ].
	ranks keysAndValuesDo: [ :eachShape :eachRank | (nodesByRank at: eachRank) add: eachShape ].
	currentX := 50.
	horizontalGap := 60.
	verticalGap := 50.
	0 to: maxRank do: [ :eachRankIndex |
			| columnShapes columnMaxWidth totalColumnHeight runningY |
			columnShapes := nodesByRank at: eachRankIndex.
			columnShapes ifNotEmpty: [
					columnMaxWidth := (columnShapes collect: [ :eachShape | eachShape extent x ]) max.
					totalColumnHeight := (columnShapes sum: [ :eachShape | eachShape extent y ]) + (columnShapes size - 1 * verticalGap).
					runningY := 0 - (totalColumnHeight / 2).
					columnShapes do: [ :eachShape |
							| shapeCenterY |
							shapeCenterY := runningY + (eachShape extent y / 2).
							eachShape translateTo: currentX + (columnMaxWidth / 2) @ shapeCenterY.
							runningY := runningY + eachShape extent y + verticalGap ].
					currentX := currentX + columnMaxWidth + horizontalGap ] ]
]

{ #category : 'layouts' }
OPBPMNLayouter >> layoutInnerContentOf: aContainerElement shapes: directShapes edges: directEdges [
	"Dispatches inner layout algorithm based on whether the container is a subprocess, pool with lanes, or unpartitioned pool."
	(aContainerElement isKindOf: OPBPMNSubProcessShape) ifTrue: [
		^ self layoutSubProcessContent: aContainerElement shapes: directShapes edges: directEdges ].
	((aContainerElement isKindOf: OPBPMNPoolShape) and: [ aContainerElement hasLanes ]) ifTrue: [
		^ self layoutPoolWithLanes: aContainerElement shapes: directShapes ].
	self layoutPoolContent: aContainerElement shapes: directShapes edges: directEdges
]

{ #category : 'layouts' }
OPBPMNLayouter >> layoutPoolContent: aPoolShape shapes: directShapes edges: directEdges [
	"Arranges pool flow nodes horizontally and secondary shapes around them."

	| secondaryShapes flowShapes flowEdges |
	secondaryShapes := (directShapes select: [ :eachShape | eachShape model isSecondaryLayoutShape ]) asGroup.
	flowShapes := (directShapes copyWithoutAll: secondaryShapes) asGroup.
	flowEdges := self sequenceFlowLayoutEdgesForNodes: flowShapes.
	self layoutHorizontalFlowShapes: flowShapes edges: flowEdges.
	self layoutSecondaryShapes: secondaryShapes
]

{ #category : 'layouting' }
OPBPMNLayouter >> layoutPoolWithLanes: aPoolShape shapes: aCollectionOfLaneShapes [

	| lanes allFlowShapes allSecondaryShapes flowEdges ranks maxRank nodesByRank columnCenters currentX horizontalGap startX startY currentY allNodes poolInnerWidth |
	lanes := aPoolShape laneShapes.
	lanes ifEmpty: [ ^ self ].

	allFlowShapes := (lanes flatCollect: [ :eachLane |
		                  eachLane directNodeRoassalShapes reject: [ :eachShape | eachShape model isSecondaryLayoutShape ] ]) asGroup.

	allSecondaryShapes := (lanes flatCollect: [ :eachLane |
		                       eachLane directNodeRoassalShapes select: [ :eachShape | eachShape model isSecondaryLayoutShape ] ])
		                      asGroup.

	flowEdges := self sequenceFlowLayoutEdgesForNodes: allFlowShapes.

	ranks := Dictionary new.
	allFlowShapes do: [ :eachShape | ranks at: eachShape put: 0 ].
	allFlowShapes size timesRepeat: [
			flowEdges do: [ :eachEdge |
					| sourceRank targetRank |
					sourceRank := ranks at: eachEdge key.
					targetRank := ranks at: eachEdge value.
					targetRank < (sourceRank + 1) ifTrue: [ ranks at: eachEdge value put: sourceRank + 1 ] ] ].

	maxRank := ranks values ifEmpty: [ 0 ] ifNotEmpty: [ :valuesCollection | valuesCollection max ].
	nodesByRank := Dictionary new.
	0 to: maxRank do: [ :eachRank | nodesByRank at: eachRank put: OrderedCollection new ].
	ranks keysAndValuesDo: [ :eachShape :eachRank | (nodesByRank at: eachRank) add: eachShape ].

	columnCenters := Dictionary new.
	currentX := 85.
	horizontalGap := 60.

	0 to: maxRank do: [ :eachRankIndex |
			| columnShapes columnMaxWidth columnCenterX |
			columnShapes := nodesByRank at: eachRankIndex.
			columnShapes ifNotEmpty: [
					columnMaxWidth := (columnShapes collect: [ :eachShape | eachShape extent x ]) max.
					columnCenterX := currentX + (columnMaxWidth / 2).
					columnCenters at: eachRankIndex put: columnCenterX.
					currentX := currentX + columnMaxWidth + horizontalGap ] ].

	lanes do: [ :eachLane |
			0 to: maxRank do: [ :eachRankIndex |
					| columnShapes columnCenterX |
					columnShapes := (nodesByRank at: eachRankIndex) select: [ :eachShape | eachShape model owningElement == eachLane ].
					columnShapes ifNotEmpty: [
							| totalColumnHeight runningY |
							columnCenterX := columnCenters at: eachRankIndex.
							totalColumnHeight := (columnShapes sum: [ :eachShape | eachShape extent y ]) + (columnShapes size - 1 * 40).
							runningY := 0 - (totalColumnHeight / 2).
							columnShapes do: [ :eachShape |
									eachShape translateTo: columnCenterX @ (runningY + (eachShape extent y / 2)).
									runningY := runningY + eachShape extent y + 40 ] ] ] ].

	self layoutSecondaryShapes: allSecondaryShapes.

	allNodes := (lanes flatCollect: #directNodeRoassalShapes) asGroup.
	poolInnerWidth := allNodes ifEmpty: [ 620 ] ifNotEmpty: [ (allNodes encompassingRectangle right + 40 max: 620) asInteger ].

	startX := 0.
	startY := 0.
	currentY := startY.

	lanes do: [ :eachLane |
			| laneNodes calculatedHeight laneCenterX laneCenterY eachLaneShape |
			laneNodes := eachLane directNodeRoassalShapes.
			calculatedHeight := laneNodes ifEmpty: [ 130 ] ifNotEmpty: [
					                    | nodesRect |
					                    nodesRect := (RSGroup withAll: laneNodes) encompassingRectangle.
					                    (nodesRect height + 70 max: 130) asInteger ].
			eachLane laneHeight: calculatedHeight.

			laneCenterY := currentY + (calculatedHeight / 2).
			laneCenterX := startX + aPoolShape nameAreaWidth + (poolInnerWidth / 2).

			laneNodes ifNotEmpty: [
					| nodesRect deltaY |
					nodesRect := (RSGroup withAll: laneNodes) encompassingRectangle.
					deltaY := laneCenterY - nodesRect floatCenter y.
					(RSGroup withAll: laneNodes) translateBy: 0 @ deltaY ].

			eachLaneShape := eachLane roassalShape.
			eachLaneShape
				extent: poolInnerWidth @ calculatedHeight;
				translateTo: laneCenterX @ laneCenterY.

			currentY := currentY + calculatedHeight ].

	aPoolShape roassalShape extent: poolInnerWidth + aPoolShape nameAreaWidth @ currentY.
	aPoolShape roassalShape translateTo: startX + (poolInnerWidth + aPoolShape nameAreaWidth / 2) @ (startY + (currentY / 2)).
	aPoolShape lastRectangle: aPoolShape roassalShape encompassingRectangle.
	aPoolShape updateNameArea
]

{ #category : 'layouts' }
OPBPMNLayouter >> layoutSecondaryShapes: aCollectionOfSecondaryShapes [
	"Positions annotations above and data objects below their associated flow nodes or sequence flows."

	aCollectionOfSecondaryShapes do: [ :eachSecondaryShape |
			(eachSecondaryShape model isKindOf: OPBPMNAnnotationShape) ifTrue: [
					diagramController controllers
						detect: [ :eachController |
								(eachController isKindOf: OPBPMNAssociationController) and: [
									eachController source roassalShape == eachSecondaryShape or: [ eachController target roassalShape == eachSecondaryShape ] ] ]
						ifFound: [ :associationController |
								self
									positionSecondaryShape: eachSecondaryShape
									relativeToController: (self oppositeEndpointControllerOf: associationController fromShape: eachSecondaryShape)
									above: true ] ].
			(eachSecondaryShape model isKindOf: OPBPMNDataObjectShape) ifTrue: [
					| anchorConnectionController |
					anchorConnectionController := diagramController controllers
						                              detect: [ :eachController |
								                              (eachController isKindOf: OPBPMNDataFlowController) and: [
									                              eachController source roassalShape == eachSecondaryShape or: [
										                              eachController target roassalShape == eachSecondaryShape ] ] ]
						                              ifNone: [
								                              diagramController controllers
									                              detect: [ :eachController |
											                              (eachController isKindOf: OPBPMNAssociationController) and: [
													                              (eachController source roassalShape == eachSecondaryShape or: [
														                               eachController target roassalShape == eachSecondaryShape ]) and: [
														                              (self oppositeEndpointControllerOf: eachController fromShape: eachSecondaryShape)
															                              isKindOf: OPBPMNFlowController ] ] ]
									                              ifNone: [ nil ] ].
					anchorConnectionController ifNotNil: [
							self
								positionSecondaryShape: eachSecondaryShape
								relativeToController: (self oppositeEndpointControllerOf: anchorConnectionController fromShape: eachSecondaryShape)
								above: false ] ] ]
]

{ #category : 'layouts' }
OPBPMNLayouter >> layoutSubProcessContent: aSubProcessShape shapes: directShapes edges: directEdges [
	"Arranges inner nodes of a subprocess with horizontal dominance tree layout."

	directShapes ifNotEmpty: [
			directShapes size = 1
				ifTrue: [ directShapes first translateTo: 0 @ 0 ]
				ifFalse: [
						RSHorizontalDominanceTreeLayout new
							horizontalGap: 50;
							verticalGap: 35;
							on: directShapes.
						directShapes translateTo: 0 @ 0 ] ]
]

{ #category : 'private' }
OPBPMNLayouter >> oppositeEndpointControllerOf: aRelationshipController fromShape: aRoassalShape [

	^ aRelationshipController source roassalShape == aRoassalShape
		  ifTrue: [ aRelationshipController target ]
		  ifFalse: [ aRelationshipController source ]
]

{ #category : 'private' }
OPBPMNLayouter >> positionSecondaryShape: aSecondaryShape relativeToController: aTargetController above: aBoolean [

	| anchorPoint anchorHalfHeight offsetY |
	aTargetController diagramElement isEdge
		ifTrue: [
				anchorPoint := OPRSEdgeEndpointAnchor pointOn: aTargetController roassalShape atBalance: 0.5.
				anchorHalfHeight := 0 ]
		ifFalse: [
				anchorPoint := aTargetController roassalShape position.
				anchorHalfHeight := aTargetController roassalShape height / 2 ].
	offsetY := anchorHalfHeight + (aSecondaryShape height / 2) + 25.
	aSecondaryShape translateTo: anchorPoint x @ (aBoolean
			 ifTrue: [ anchorPoint y - offsetY ]
			 ifFalse: [ anchorPoint y + offsetY ])
]

{ #category : 'processing' }
OPBPMNLayouter >> sequenceFlowLayoutEdgesForNodes: aCollectionOfShapes [
	"Answers associations representing sequence flow dependencies (sourceShape -> targetShape)."

	| flowControllers |
	flowControllers := diagramController controllers select: [ :eachController | eachController isKindOf: OPBPMNFlowController ].
	^ flowControllers
		  collect: [ :eachFlowController |
				  | sourceShape targetShape |
				  sourceShape := self directShapeIn: aCollectionOfShapes forController: eachFlowController source.
				  targetShape := self directShapeIn: aCollectionOfShapes forController: eachFlowController target.
				  sourceShape -> targetShape ]
		  thenSelect: [ :sourceAndTargetShape |
				  | sourceShape targetShape |
				  sourceShape := sourceAndTargetShape key.
				  targetShape := sourceAndTargetShape value.
				  sourceShape isNotNil and: [ targetShape isNotNil and: [ sourceShape ~~ targetShape ] ] ]
]

{ #category : 'private' }
OPBPMNLayouter >> topLevelEdgesFor: aCollectionOfShapes [
	"Answers top-level edges interconnecting the given shapes, including derived cross-container message and sequence flow edges."

	| edges seenPairs |
	edges := OrderedCollection withAll: (self innerEdgesFor: aCollectionOfShapes).
	seenPairs := edges collect: [ :eachEdge | eachEdge from -> eachEdge to ] as: Set.
	diagramController controllers do: [ :eachController |
			((eachController isKindOf: OPBPMNMessageFlowController) or: [ eachController isKindOf: OPBPMNFlowController ]) ifTrue: [
					| sourceShape targetShape |
					sourceShape := self directShapeIn: aCollectionOfShapes forController: eachController source.
					targetShape := self directShapeIn: aCollectionOfShapes forController: eachController target.
					(sourceShape isNotNil and: [ targetShape isNotNil and: [ sourceShape ~~ targetShape ] ]) ifTrue: [
							| pair |
							pair := sourceShape -> targetShape.
							(seenPairs includes: pair) ifFalse: [
									seenPairs add: pair.
									edges add: (RSLine new
											 from: sourceShape;
											 to: targetShape;
											 yourself) ] ] ] ].
	^ edges asGroup
]

{ #category : 'layouts' }
OPBPMNLayouter >> wirePositionPropagationFor: aContainerElement children: aCollectionOfShapes [
	"Subscribes to container shape position change to synchronously translate inner lane or direct flow nodes."

	| innerShapesToPropagate |
	innerShapesToPropagate := OrderedCollection new.
	((aContainerElement isKindOf: OPBPMNPoolShape) and: [ aContainerElement hasLanes ])
		ifTrue: [ aContainerElement laneShapes do: [ :eachLane | innerShapesToPropagate addAll: eachLane directNodeRoassalShapes ] ]
		ifFalse: [ innerShapesToPropagate addAll: aCollectionOfShapes ].
	super wirePositionPropagationFor: aContainerElement children: innerShapesToPropagate asGroup
]
