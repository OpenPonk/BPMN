"
Validation rule warning when an error boundary event on a sub-process has no matching error end event inside the sub-process.
"
Class {
	#name : 'OPBPMNBE03BoundaryErrorSibling',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNBE03BoundaryErrorSibling class >> targetClass [

	^ OPBPMNBoundaryEventModel
]

{ #category : 'validating' }
OPBPMNBE03BoundaryErrorSibling >> validateObject: anObject inModel: aModelContext [

	anObject type = OPBPMNNodeType Error ifFalse: [ ^ {  } ].
	(anObject owner isKindOf: OPBPMNSubProcessModel) ifFalse: [ ^ {  } ].
	(anObject owner elements anySatisfy: [ :each | (each isKindOf: OPBPMNEndEventModel) and: [ each type = OPBPMNNodeType Error ] ])
		ifTrue: [ ^ {  } ].
	^ { (self warningFor: anObject code: 'BE03' detail: 'should have pair Error End Event in Sub-Process.') }
]
