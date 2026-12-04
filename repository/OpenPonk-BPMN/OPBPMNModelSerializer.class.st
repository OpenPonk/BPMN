"
STON serializer for BPMN domain models with feature-gated export versioning. Exports version 2 for ordinary BPMN models so they remain loadable in OpenPonk 5.x, and exports version 3 when any flow model carries attached associations.
"
Class {
	#name : 'OPBPMNModelSerializer',
	#superclass : 'OPStonModelSerializer',
	#category : 'OpenPonk-BPMN-Plugin',
	#package : 'OpenPonk-BPMN',
	#tag : 'Plugin'
}

{ #category : 'accessing' }
OPBPMNModelSerializer >> exportVersionForModel: aModel [

	(aModel allElements anySatisfy: [ :each | (each isKindOf: OPBPMNAbstractFlowModel) and: [ each associations isNotEmpty ] ])
		ifTrue: [ ^ 3 ].
	^ super exportVersionForModel: aModel
]
