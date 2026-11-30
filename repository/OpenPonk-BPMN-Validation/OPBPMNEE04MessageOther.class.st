"
Validation rule verifying that End Events carry outgoing message flows only when typed as Message Send or Multiple Throw.
"
Class {
	#name : 'OPBPMNEE04MessageOther',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNEE04MessageOther class >> targetClass [

	^ OPBPMNEndEventModel
]

{ #category : 'validating' }
OPBPMNEE04MessageOther >> validateObject: anObject inModel: aModelContext [

	(anObject outgoing anySatisfy: [ :each | each isKindOf: OPBPMNMessageFlowModel ]) ifTrue: [
			(anObject type = OPBPMNNodeType Send or: [ anObject type = OPBPMNNodeType MultipleThrow ]) ifFalse: [
				^ { (self errorFor: anObject code: 'EE04' detail: 'can have outgoing Message Flow only as Message or Multiple type.') } ] ].
	^ {  }
]
