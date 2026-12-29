"
I am a visitor that traverses the OpenPonk BPMN domain model (including nodes, events, sequence flows, participants, and diagram definitions) and orchestrates the generation of the corresponding BPMN XML structure.
"
Class {
	#name : 'OPBPMNXMLWriterVisitor',
	#superclass : 'Object',
	#instVars : [
		'writer',
		'allFlows',
		'allMessageFlows',
		'namespace',
		'exportedAssociations'
	],
	#category : 'OpenPonk-BPMN-XML-Writer',
	#package : 'OpenPonk-BPMN-XML',
	#tag : 'Writer'
}

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> addFlow: aFlow [
	allFlows add: aFlow.
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> addMessageFlow: aFlow [
	allMessageFlows add: aFlow.
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> allFlows [
	^ allFlows
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> allMessageFlows [
	^ allMessageFlows
]

{ #category : 'private' }
OPBPMNXMLWriterVisitor >> boundaryEventsFor: aCollectionOfElements [

	^ (aCollectionOfElements flatCollect: [ :eachElement |
		   eachElement elements select: [ :eachChild |
			   (eachChild isKindOf: OPBPMNBoundaryEventModel) and: [ eachChild owner = eachElement ] ] ]) asSet
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> contents [
	^ writer contents
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> diagramNamespace [
	^ 'bpmndi:'
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> initialize [

	super initialize.
	writer := XMLWriter new.
	writer formatter: OPBPMNXMLPrettyWriter new.
	writer lineBreak: '&#10;'.
	writer xml encoding: 'UTF-8'.
	namespace := 'bpmn:'.
	allFlows := OrderedCollection new.
	allMessageFlows := OrderedCollection new.
	exportedAssociations := IdentitySet new
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> namespace [
	^ namespace
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> namespace: aValue [
	namespace := aValue
]

{ #category : 'visiting' }
OPBPMNXMLWriterVisitor >> removeFlow: aFlow [
	aFlow ifNotNil: [ allFlows remove: aFlow ifAbsent: [ nil ] ]
]

{ #category : 'visiting' }
OPBPMNXMLWriterVisitor >> visit: aRootElement [
	| model diagramRoot |
	(aRootElement respondsTo: #model)
		ifTrue: [
			model := aRootElement model.
			diagramRoot := aRootElement ]
		ifFalse: [
			model := aRootElement.
			diagramRoot := nil ].
	writer
		tag: self namespace , 'definitions'
		attributes: {
			'targetNamespace' -> 'https://openponk.org/' .
			'xmlns:xsi' -> 'http://www.w3.org/2001/XMLSchema-instance' .
			'xmlns:di' -> 'http://www.omg.org/spec/DD/20100524/DI' .
			'xmlns:bpmndi' -> 'http://www.omg.org/spec/BPMN/20100524/DI' .
			'xmlns:dc' -> 'http://www.omg.org/spec/DD/20100524/DC' .
			'xmlns:semantic' -> 'http://www.omg.org/spec/BPMN/20100524/MODEL' .
			'xmlns:bpmn' -> 'http://www.omg.org/spec/BPMN/20100524/MODEL' }
		with: [
			self visitSemantic: model.
			diagramRoot ifNotNil: [ self visitDiagram: diagramRoot ] ]
]

{ #category : 'visiting' }
OPBPMNXMLWriterVisitor >> visitAssociationsFor: aCollectionOfElements [

	| associations |
	associations := aCollectionOfElements
		                flatCollect: [ :eachElement |
				                | elementAssociations |
				                elementAssociations := OrderedCollection new.
				                ((eachElement isKindOf: OPBPMNNodeModel) or: [ eachElement isKindOf: OPBPMNAbstractFlowModel ]) ifTrue: [
					                elementAssociations addAll: eachElement associations ].
				                (eachElement isKindOf: OPBPMNSemanticNodeModel) ifTrue: [
						                elementAssociations addAll: (eachElement flows select: [ :eachFlow |
								                 (eachFlow isKindOf: OPBPMNAssociationModel) or: [ eachFlow isKindOf: OPBPMNDataFlowModel ] ]) ].
				                elementAssociations ]
		                as: Set.
	associations do: [ :eachAssociation |
			(exportedAssociations includes: eachAssociation) ifFalse: [
					exportedAssociations add: eachAssociation.
					self visitElement: eachAssociation ] ]
]

{ #category : 'visiting' }
OPBPMNXMLWriterVisitor >> visitBoundaryEventsFor: aCollectionOfElements [

	(self boundaryEventsFor: aCollectionOfElements) do: [ :eachBoundaryEvent | self visitElement: eachBoundaryEvent ]
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> visitDiagram: aRootElement [

	| modelName |
	modelName := aRootElement model name ifNil: [ '' ].
	writer
		tag: self diagramNamespace , 'BPMNDiagram'
		attributes:
		(Array with: 'id' -> ('BPMNDiagram_' , aRootElement model uuid asString) with: 'name' -> modelName with: 'resolution' -> '96.0')
		with: [
				writer
					tag: self diagramNamespace , 'BPMNPlane'
					attributes: (Array with: 'bpmnElement' -> (String streamContents: [ :stream |
									  stream << aRootElement model printType.
									  stream << '_'.
									  stream << aRootElement model uuid asString ]))
					with: [ aRootElement controllers do: [ :each | self visitDiagramElement: each ] ] ]
]

{ #category : 'visiting' }
OPBPMNXMLWriterVisitor >> visitDiagramBoundsFor: aDiagramElement [

	writer tag: 'dc:Bounds' attributes: (Array
			 with: 'height' -> aDiagramElement height asString
			 with: 'width' -> aDiagramElement width asString
			 with: 'x' -> (aDiagramElement position x - (aDiagramElement width / 2.0)) asString
			 with: 'y' -> (aDiagramElement position y - (aDiagramElement height / 2.0)) asString).
	writer tag: self diagramNamespace , 'BPMNLabel'
]

{ #category : 'visiting' }
OPBPMNXMLWriterVisitor >> visitDiagramElement: anElement [

	anElement isDiagramOnly ifTrue: [ ^ self ].
	(anElement isKindOf: OPBPMNEdgeController) ifTrue: [ ^ self visitDiagramFlow: anElement ].
	(anElement isKindOf: OPBPMNPoolController) ifTrue: [ ^ self visitDiagramParticipant: anElement ].
	writer
		tag: self diagramNamespace , 'BPMNShape'
		attributes: (Array with: 'bpmnElement' -> (anElement model printIdType , anElement model uuid asString))
		with: [ self visitDiagramBoundsFor: anElement diagramElement ]
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> visitDiagramFlow: anElement [

	writer
		tag: self diagramNamespace , 'BPMNEdge'
		attributes: (Array with: 'bpmnElement' -> (anElement model printIdType , anElement model uuid asString))
		with: [
				(self waypointsForDiagramFlow: anElement) do: [ :eachPoint |
					writer tag: 'di:waypoint' attributes: (Array with: 'x' -> eachPoint x asString with: 'y' -> eachPoint y asString) ] ]
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> visitDiagramParticipant: anElement [

	writer
		tag: self diagramNamespace , 'BPMNShape'
		attributes: (Array with: 'bpmnElement' -> ('participant_' , anElement model uuid asString))
		with: [ self visitDiagramBoundsFor: anElement diagramElement ]
]

{ #category : 'visiting' }
OPBPMNXMLWriterVisitor >> visitElement: anElement [

	(anElement isKindOf: OPBPMNActivityModel) ifTrue: [ ^ self visitElementActivity: anElement ].
	(anElement isKindOf: OPBPMNBoundaryEventModel) ifTrue: [ ^ self visitElementBoundaryEvent: anElement ].
	(anElement isKindOf: OPBPMNEventModel) ifTrue: [ ^ self visitElementEvent: anElement ].
	(anElement isKindOf: OPBPMNAnnotationModel) ifTrue: [ ^ self visitElementAnnotation: anElement ].
	((anElement isKindOf: OPBPMNAssociationModel) or: [ anElement isKindOf: OPBPMNDataFlowModel ]) ifTrue: [
		^ self visitElementAssociation: anElement ].
	(anElement isKindOf: OPBPMNSubProcessModel) ifTrue: [ ^ self visitElementSubProcess: anElement ].

	writer
		tag: self namespace , anElement printType
		attributes:
		(Array with: 'name' -> (anElement name ifNil: [ '' ]) with: 'id' -> (anElement printIdType , anElement uuid asString))
		with: [
				(anElement isKindOf: OPBPMNPoolModel) ifTrue: [
						| poolElements |
						poolElements := anElement hasLanes
							                ifTrue: [
									                | collected |
									                self visitLaneSet: anElement.
									                collected := OrderedCollection new.
									                anElement lanes do: [ :eachLane | collected addAll: eachLane elements ].
									                collected addAll: (anElement elements reject: [ :eachChild | eachChild isKindOf: OPBPMNLaneModel ]).
									                collected ]
							                ifFalse: [ anElement nodes ].
						poolElements do: [ :eachElement | self visitElement: eachElement ].
						self visitBoundaryEventsFor: poolElements.
						self visitAssociationsFor: poolElements , self allFlows.
						self allFlows do: [ :eachFlow | self visitFlow: eachFlow type: 'sequenceFlow' ].
						self allFlows copy do: [ :eachFlow | self removeFlow: eachFlow ] ].
				((anElement isKindOf: OPBPMNSemanticNodeModel) and: [ (anElement isKindOf: OPBPMNPoolModel) not ]) ifTrue: [
						anElement incoming
							select: [ :eachFlow | eachFlow isKindOf: OPBPMNFlowModel ]
							thenDo: [ :eachFlow | self visitFlowRef: eachFlow inOut: 'incoming' ].
						anElement outgoing
							select: [ :eachFlow | eachFlow isKindOf: OPBPMNFlowModel ]
							thenDo: [ :eachFlow | self visitFlowRef: eachFlow inOut: 'outgoing' ] ] ]
]

{ #category : 'visiting' }
OPBPMNXMLWriterVisitor >> visitElementActivity: anElement [

	| attributes |
	attributes := OrderedCollection new.
	attributes add: 'name' -> (anElement name ifNil: [ '' ]).
	attributes add: 'id' -> (anElement printIdType , anElement uuid asString).
	anElement executableAttribute isNotEmpty ifTrue: [
		attributes add: anElement executableAttribute -> anElement executableAttributeValue ].
	writer tag: self namespace , anElement printType attributes: attributes asArray with: [
			anElement incoming
				select: [ :each | each isKindOf: OPBPMNFlowModel ]
				thenDo: [ :each | self visitFlowRef: each inOut: 'incoming' ].
			anElement outgoing
				select: [ :each | each isKindOf: OPBPMNFlowModel ]
				thenDo: [ :each | self visitFlowRef: each inOut: 'outgoing' ] ]
]

{ #category : 'visiting' }
OPBPMNXMLWriterVisitor >> visitElementAnnotation: anAnnotation [
	writer
		tag: self namespace , anAnnotation printType
		attributes: (Array with: 'id' -> (anAnnotation printIdType , anAnnotation uuid asString))
		with: [
			writer
				tag: self namespace , 'text'
				with: (anAnnotation text ifNil: [ '' ]) ]
]

{ #category : 'visiting' }
OPBPMNXMLWriterVisitor >> visitElementAssociation: anAssociation [
	| attributes |
	attributes := OrderedCollection new.
	attributes add: 'id' -> (anAssociation printIdType , anAssociation uuid asString).
	anAssociation source ifNotNil: [ :sourceModel |
		attributes add: 'sourceRef' -> (sourceModel printIdType , sourceModel uuid asString) ].
	anAssociation target ifNotNil: [ :targetModel |
		attributes add: 'targetRef' -> (targetModel printIdType , targetModel uuid asString) ].
	(anAssociation respondsTo: #associationDirection) ifTrue: [
		anAssociation associationDirection ifNotNil: [ :direction |
			attributes add: 'associationDirection' -> direction asString ] ].
	writer
		tag: self namespace , anAssociation printType
		attributes: attributes asArray
]

{ #category : 'visiting' }
OPBPMNXMLWriterVisitor >> visitElementBoundaryEvent: aBoundaryEvent [

	| attributes host |
	attributes := OrderedCollection new.
	attributes add: 'id' -> (aBoundaryEvent printIdType , aBoundaryEvent uuid asString).
	attributes add: 'name' -> (aBoundaryEvent name ifNil: [ '' ]).
	host := aBoundaryEvent owner.
	host ifNotNil: [ attributes add: 'attachedToRef' -> (host printIdType , host uuid asString) ].
	aBoundaryEvent isNonInterrupting ifTrue: [ attributes add: 'cancelActivity' -> 'false' ].
	writer tag: self namespace , aBoundaryEvent printType attributes: attributes asArray with: [
			aBoundaryEvent incoming
				select: [ :each | each isKindOf: OPBPMNFlowModel ]
				thenDo: [ :each | self visitFlowRef: each inOut: 'incoming' ].
			aBoundaryEvent outgoing
				select: [ :each | each isKindOf: OPBPMNFlowModel ]
				thenDo: [ :each | self visitFlowRef: each inOut: 'outgoing' ].
			aBoundaryEvent type = OPBPMNNodeType Timer ifTrue: [ self visitElementEventTimer: aBoundaryEvent ] ]
]

{ #category : 'visiting' }
OPBPMNXMLWriterVisitor >> visitElementEvent: anElement [

	| attributes |
	attributes := OrderedCollection new.
	attributes add: 'name' -> (anElement name ifNil: [ '' ]).
	attributes add: 'id' -> (anElement printIdType , anElement uuid asString).
	anElement executableAttribute isNotEmpty ifTrue: [
		attributes add: anElement executableAttribute -> anElement executableAttributeValue ].
	writer tag: self namespace , anElement printType attributes: attributes asArray with: [
			anElement incoming
				select: [ :each | each isKindOf: OPBPMNFlowModel ]
				thenDo: [ :each | self visitFlowRef: each inOut: 'incoming' ].
			anElement outgoing
				select: [ :each | each isKindOf: OPBPMNFlowModel ]
				thenDo: [ :each | self visitFlowRef: each inOut: 'outgoing' ].
			anElement type = OPBPMNNodeType Timer ifTrue: [ self visitElementEventTimer: anElement ] ]
]

{ #category : 'visiting' }
OPBPMNXMLWriterVisitor >> visitElementEventTimer: anElement [

	| hasExpression timerTypeValue |
	timerTypeValue := anElement timerType.
	hasExpression := timerTypeValue ~= #none and: [ timerTypeValue isNotEmpty ].
	writer
		tag: self namespace , 'timerEventDefinition'
		attributes: (Array with: 'id' -> ('timerEventDefinition_' , anElement uuid asString))
		with: [
				hasExpression ifTrue: [
						writer
							tag: self namespace , timerTypeValue asString
							attributes: (Array with: 'xsi:type' -> 'semantic:tFormalExpression')
							with: anElement timerValue ] ]
]

{ #category : 'visiting' }
OPBPMNXMLWriterVisitor >> visitElementSubProcess: aSubProcess [

	| innerElements innerBoundaryEvents innerNodesAndBoundaries innerFlows |
	innerElements := aSubProcess elements reject: [ :each |
		                 (each isKindOf: OPBPMNEdgeModel) or: [
			                 (each isKindOf: OPBPMNBoundaryEventModel) and: [ each owner = aSubProcess ] ] ].
	writer
		tag: self namespace , aSubProcess printType
		attributes:
		(Array with: 'name' -> (aSubProcess name ifNil: [ '' ]) with: 'id' -> (aSubProcess printIdType , aSubProcess uuid asString))
		with: [
				aSubProcess incoming
					select: [ :each | each isKindOf: OPBPMNFlowModel ]
					thenDo: [ :each | self visitFlowRef: each inOut: 'incoming' ].
				aSubProcess outgoing
					select: [ :each | each isKindOf: OPBPMNFlowModel ]
					thenDo: [ :each | self visitFlowRef: each inOut: 'outgoing' ].
				innerElements do: [ :each | self visitElement: each ].
				innerBoundaryEvents := self boundaryEventsFor: innerElements.
				innerBoundaryEvents do: [ :eachBoundaryEvent | self visitElement: eachBoundaryEvent ].
				innerNodesAndBoundaries := innerElements , innerBoundaryEvents asArray.
				innerFlows := (aSubProcess elements select: [ :each | each isKindOf: OPBPMNEdgeModel ]) asSet.
				innerFlows addAll: (self allFlows select: [ :eachFlow |
						 (innerNodesAndBoundaries includes: eachFlow source) and: [ innerNodesAndBoundaries includes: eachFlow target ] ]).
				self visitAssociationsFor: innerNodesAndBoundaries , innerFlows asArray.
				innerFlows do: [ :each |
						self visitFlow: each type: 'sequenceFlow'.
						self removeFlow: each ] ]
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> visitFlow: aFlow type: aType [

	aType = aFlow printType ifTrue: [
			writer tag: self namespace , aFlow printType attributes: (Array
					 with: 'sourceRef' -> (self xmlRefIdFor: aFlow source)
					 with: 'targetRef' -> (self xmlRefIdFor: aFlow target)
					 with: 'name' -> (aFlow name ifNil: [ '' ])
					 with: 'id' -> (aFlow printIdType , aFlow uuid asString)) ]
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> visitFlowRef: aFlow inOut: inOut [
"<bpmn:outgoing>_6-0e5130ce-1e7d-0d00-a4c6-bd810e3ea2c6</bpmn:outgoing> or"
"<bpmn:incoming>_6-0e5130ce-1e7d-0d00-a4c7-8c720e3ea2c6</bpmn:incoming>"
	inOut = 'outgoing'
		ifTrue: [ aFlow printType = 'messageFlow'
				ifTrue: [ self addMessageFlow: aFlow ]
				ifFalse: [ self addFlow: aFlow ] ].
	writer
		tag: self namespace , inOut
		with: aFlow printIdType , aFlow uuid asString
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> visitLaneSet: aPool [
	writer
		tag: self namespace , 'laneSet'
		attributes: (Array with: 'id' -> ('laneSet_' , aPool uuid asString))
		with: [
			aPool lanes do: [ :eachLane |
				writer
					tag: self namespace , 'lane'
					attributes: (Array
						with: 'name' -> (eachLane name ifNil: [ '' ])
						with: 'id' -> (eachLane printIdType , eachLane uuid asString))
					with: [
						eachLane flowNodes do: [ :eachNode |
							writer
								tag: self namespace , 'flowNodeRef'
								with: eachNode printIdType , eachNode uuid asString ] ] ] ]
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> visitParticipantRef: anElement [

	writer tag: self namespace , 'participant' attributes: (Array
			 with: 'id' -> ('participant_' , anElement uuid asString)
			 with: 'name' -> (anElement name ifNil: [ '' ])
			 with: 'processRef' -> (anElement printIdType , anElement uuid asString))
]

{ #category : 'visiting' }
OPBPMNXMLWriterVisitor >> visitSemantic: aRootElement [

	| allNodes hasPools |
	allNodes := aRootElement nodes.
	hasPools := allNodes anySatisfy: [ :each | each isKindOf: OPBPMNPoolModel ].
	hasPools
		ifFalse: [
				writer
					tag: self namespace , aRootElement printType
					attributes:
						(Array with: 'isExecutable' -> aRootElement isExecutable asString with: 'id' -> (String streamContents: [ :stream |
									  stream << aRootElement printType.
									  stream << '_'.
									  stream << aRootElement uuid asString ]))
					with: [
							allNodes do: [ :each | self visitElement: each ].
							self visitBoundaryEventsFor: allNodes.
							self visitAssociationsFor: allNodes , self allFlows.
							self allFlows do: [ :each | self visitFlow: each type: 'sequenceFlow' ] ] ]
		ifTrue: [
				| msgFlows |
				msgFlows := (aRootElement allElements select: [ :each | each isKindOf: OPBPMNMessageFlowModel ]) asSet.
				msgFlows do: [ :each | self addMessageFlow: each ].
				allNodes reject: [ :each | each isKindOf: OPBPMNAnnotationModel ] thenDo: [ :each | self visitElement: each ].
				writer
					tag: self namespace , 'collaboration'
					attributes: (Array with: 'id' -> (String streamContents: [ :stream |
									  stream << aRootElement printType.
									  stream << '_'.
									  stream << aRootElement uuid asString ]))
					with: [
							allNodes select: [ :each | each isKindOf: OPBPMNPoolModel ] thenDo: [ :each | self visitParticipantRef: each ].
							self allMessageFlows do: [ :each | self visitFlow: each type: 'messageFlow' ].
							allNodes select: [ :each | each isKindOf: OPBPMNAnnotationModel ] thenDo: [ :each | self visitElement: each ].
							self visitAssociationsFor: allNodes , self allMessageFlows ] ]
]

{ #category : 'private' }
OPBPMNXMLWriterVisitor >> waypointsForDiagramFlow: anElement [

	| diagramElement |
	diagramElement := anElement diagramElement.
	^ diagramElement isRendered
		  ifTrue: [ diagramElement roassalShape controlPoints ]
		  ifFalse: [ diagramElement waypoints ]
]

{ #category : 'initialization' }
OPBPMNXMLWriterVisitor >> writer [
	^ writer
]

{ #category : 'private' }
OPBPMNXMLWriterVisitor >> xmlRefIdFor: aModel [

	(aModel isKindOf: OPBPMNPoolModel) ifTrue: [ ^ 'participant_' , aModel uuid asString ].
	^ aModel printIdType , aModel uuid asString
]
