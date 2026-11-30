"
Validation rule ensuring that incoming message flows attach directly to a Pool only when it is a Black-Box Pool without internal elements.
"
Class {
	#name : 'OPBPMNPR05BlackBoxIncomingMessage',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNPR05BlackBoxIncomingMessage class >> targetClass [

	^ OPBPMNPoolModel
]

{ #category : 'validating' }
OPBPMNPR05BlackBoxIncomingMessage >> validateObject: anObject inModel: aModelContext [

	((anObject incoming anySatisfy: [ :each | each isKindOf: OPBPMNMessageFlowModel ]) and: [ anObject isBlackBox not ]) ifTrue: [
		^ { (self errorFor: anObject code: 'PR05' detail: 'can have incoming Message Flow only as Black-Box without elements inside.') } ].
	^ {  }
]
