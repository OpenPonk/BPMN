"
Abstract base class for BPMN 2.0 validation rules. Provides shared BPMN domain predicates (compensation activities and event sub-processes), clean rule names stripped of the OPBPMN prefix, and diagnostic message helpers.
"
Class {
	#name : 'OPBPMNValidationRule',
	#superclass : 'OPValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNValidationRule class >> documentationAnchor [

	^ (self ruleName first: 4) asLowercase
]

{ #category : 'accessing' }
OPBPMNValidationRule class >> documentationBaseUrl [

	^ 'https://github.com/OpenPonk/BPMN/blob/master/docs/validation-rules.md'
]

{ #category : 'accessing' }
OPBPMNValidationRule class >> documentationUrl [

	self isAbstract ifTrue: [ ^ '' ].
	^ self documentationUrlForAnchor: self documentationAnchor
]

{ #category : 'accessing' }
OPBPMNValidationRule class >> documentationUrlForAnchor: anAnchorString [

	^ String streamContents: [ :stream |
			  stream << self documentationBaseUrl.
			  stream << '#'.
			  stream << anAnchorString asLowercase ]
]

{ #category : 'testing' }
OPBPMNValidationRule class >> isAbstract [

	^ self == OPBPMNValidationRule
]

{ #category : 'accessing' }
OPBPMNValidationRule class >> ruleName [

	^ self name withoutPrefix: 'OPBPMN'
]

{ #category : 'validating' }
OPBPMNValidationRule >> errorFor: anObject code: aCodeString detail: aDetailString [

	^ self
		  errorFor: anObject
		  text: (self formatMessageWithCode: aCodeString for: anObject detail: aDetailString)
		  documentationReference: (self class documentationUrlForAnchor: aCodeString)
]

{ #category : 'validating' }
OPBPMNValidationRule >> errorFor: anObject code: aCodeString typedDetail: aDetailString [

	^ self
		  errorFor: anObject
		  text: (String streamContents: [ :stream |
					   stream << '('.
					   stream << aCodeString.
					   stream << ') '.
					   stream << anObject class name.
					   stream << ' of type '.
					   stream << anObject type asString.
					   stream << ' '.
					   stream << aDetailString ])
		  documentationReference: (self class documentationUrlForAnchor: aCodeString)
]

{ #category : 'private' }
OPBPMNValidationRule >> formatMessageWithCode: aCodeString for: anObject detail: aDetailString [

	^ String streamContents: [ :stream |
			  stream << '('.
			  stream << aCodeString.
			  stream << ') '.
			  stream << anObject class name.
			  stream << ' '.
			  stream << aDetailString ]
]

{ #category : 'testing' }
OPBPMNValidationRule >> isCompensationActivity: aModelObject [
	aModelObject type = OPBPMNNodeType MarkerCompensation ifTrue: [ ^ true ].
	^ aModelObject incoming anySatisfy: [ :eachEdge |
		(eachEdge isKindOf: OPBPMNAssociationModel) and: [
			(eachEdge source isKindOf: OPBPMNBoundaryEventModel) and: [
				eachEdge source type = OPBPMNNodeType CatchCompensation
					or: [ eachEdge source type = OPBPMNNodeType Compensation ] ] ] ]
]

{ #category : 'testing' }
OPBPMNValidationRule >> isEventSubProcess: aModelObject [
	| eventStartTypes hasSequenceFlow |
	(aModelObject isKindOf: OPBPMNSubProcessModel) ifFalse: [ ^ false ].
	eventStartTypes := {
		OPBPMNNodeType Error .
		OPBPMNNodeType Escalation .
		OPBPMNNodeType Compensation }.
	(aModelObject elements anySatisfy: [ :eachChild |
		(eachChild isKindOf: OPBPMNStartEventModel) and: [
			eachChild isNonInterrupting or: [
				eventStartTypes includes: eachChild type ] ] ]) ifTrue: [ ^ true ].
	hasSequenceFlow := (aModelObject incoming , aModelObject outgoing) anySatisfy: [ :eachFlow |
		eachFlow isKindOf: OPBPMNFlowModel ].
	hasSequenceFlow ifTrue: [ ^ false ].
	^ aModelObject elements anySatisfy: [ :eachChild |
		(eachChild isKindOf: OPBPMNStartEventModel) and: [
			eachChild type ~= OPBPMNNodeType None ] ]
]

{ #category : 'validating' }
OPBPMNValidationRule >> warningFor: anObject code: aCodeString detail: aDetailString [

	^ self
		  warningFor: anObject
		  text: (self formatMessageWithCode: aCodeString for: anObject detail: aDetailString)
		  documentationReference: (self class documentationUrlForAnchor: aCodeString)
]
