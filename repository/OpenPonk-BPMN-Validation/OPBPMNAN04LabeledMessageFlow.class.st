"
Validation rule checking that outgoing message flows carry a non-empty label describing the exchanged information.
"
Class {
	#name : 'OPBPMNAN04LabeledMessageFlow',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNAN04LabeledMessageFlow class >> targetClass [

	^ OPBPMNSemanticNodeModel
]

{ #category : 'validating' }
OPBPMNAN04LabeledMessageFlow >> validateObject: anObject inModel: aModelContext [

	| hasUnlabeledMessageFlow |
	hasUnlabeledMessageFlow := anObject outgoing anySatisfy: [ :eachFlow |
		                           (eachFlow isKindOf: OPBPMNMessageFlowModel) and: [
			                           eachFlow name isNil or: [ eachFlow name trimBoth isEmpty ] ] ].
	hasUnlabeledMessageFlow ifTrue: [
		^ { (self warningFor: anObject code: 'AN04' detail: 'outgoing Message Flow should be labeled.') } ].
	^ {  }
]
