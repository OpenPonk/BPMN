"
Validation rule ensuring that outgoing message flows originate directly from a Pool only when it is a Black-Box Pool without internal elements.
"
Class {
	#name : 'OPBPMNPR06BlackBoxOutgoingMessage',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNPR06BlackBoxOutgoingMessage class >> targetClass [

	^ OPBPMNPoolModel
]

{ #category : 'validating' }
OPBPMNPR06BlackBoxOutgoingMessage >> validateObject: anObject inModel: aModelContext [

	((anObject outgoing anySatisfy: [ :each | each isKindOf: OPBPMNMessageFlowModel ]) and: [ anObject isBlackBox not ]) ifTrue: [
		^ { (self errorFor: anObject code: 'PR06' detail: 'can have outgoing Message Flow only as Black-Box without elements inside.') } ].
	^ {  }
]
