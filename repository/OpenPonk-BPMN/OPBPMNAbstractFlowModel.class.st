"
I am the abstract base model for BPMN flows, establishing the semantic connection between a source and a target element in the process graph.
"
Class {
	#name : 'OPBPMNAbstractFlowModel',
	#superclass : 'OPBPMNEdgeModel',
	#instVars : [
		'associations'
	],
	#category : 'OpenPonk-BPMN-Models',
	#package : 'OpenPonk-BPMN',
	#tag : 'Models'
}

{ #category : 'instance creation' }
OPBPMNAbstractFlowModel class >> from: aSource to: aTarget [
	^ self new
		source: aSource;
		target: aTarget;
		yourself
]

{ #category : 'adding' }
OPBPMNAbstractFlowModel >> addAssociation: anAssociation [

	associations ifNil: [ associations := OrderedCollection new ].
	(associations includes: anAssociation) ifTrue: [ ^ self ].
	associations add: anAssociation.
	anAssociation source = self
		ifTrue: [
				anAssociation addedTo: self.
				self announceAdded: anAssociation ]
		ifFalse: [ self changed ]
]

{ #category : 'accessing' }
OPBPMNAbstractFlowModel >> allElements [

	^ super allElements , (self associations flatCollect: [ :each | each withAllElements ])
]

{ #category : 'accessing' }
OPBPMNAbstractFlowModel >> associations [

	^ associations ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
OPBPMNAbstractFlowModel >> edges [

	^ self associations
]

{ #category : 'testing' }
OPBPMNAbstractFlowModel >> has: anElement [

	^ (super has: anElement) or: [ self associations includes: anElement ]
]

{ #category : 'accessing' }
OPBPMNAbstractFlowModel >> incoming [

	^ self associations select: [ :each | each target = self ]
]

{ #category : 'accessing' }
OPBPMNAbstractFlowModel >> outgoing [

	^ self associations select: [ :each | each source = self ]
]

{ #category : 'accessing' }
OPBPMNAbstractFlowModel >> printIdType [
	^ '_6-'
]

{ #category : 'printing' }
OPBPMNAbstractFlowModel >> printType [
	^ self subclassResponsibility 
]

{ #category : 'accessing' }
OPBPMNAbstractFlowModel >> relatedElements [

	^ self incoming asOrderedCollection
		  addAll: self outgoing;
		  removeDuplicates;
		  yourself
]

{ #category : 'removing' }
OPBPMNAbstractFlowModel >> remove: anElement [

	(self associations includes: anElement) ifTrue: [
			anElement removeFrom: self.
			self removeAssociation: anElement.
			^ anElement ].
	^ super remove: anElement
]

{ #category : 'removing' }
OPBPMNAbstractFlowModel >> removeAssociation: anAssociation [

	associations ifNil: [ ^ self ].
	associations remove: anAssociation ifAbsent: [ ^ self ].
	associations ifEmpty: [ associations := nil ].
	self announceRemovedChild: anAssociation
]

{ #category : 'removing' }
OPBPMNAbstractFlowModel >> removeFrom: anOwner [
	target ifNotNil: [ :activeTarget |
		target := nil.
		activeTarget removeFlow: self ].
	source ifNotNil: [ :activeSource |
		source := nil.
		activeSource removeFlow: self ].
	super removeFrom: anOwner
]
