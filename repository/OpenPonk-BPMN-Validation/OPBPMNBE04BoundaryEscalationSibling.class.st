"
Validation rule warning when an escalation boundary event on a sub-process has no matching throwing escalation event inside the sub-process.
"
Class {
	#name : 'OPBPMNBE04BoundaryEscalationSibling',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNBE04BoundaryEscalationSibling class >> targetClass [

	^ OPBPMNBoundaryEventModel
]

{ #category : 'validating' }
OPBPMNBE04BoundaryEscalationSibling >> validateObject: anObject inModel: aModelContext [

	anObject type = OPBPMNNodeType Escalation ifFalse: [ ^ {  } ].
	(anObject owner isKindOf: OPBPMNSubProcessModel) ifFalse: [ ^ {  } ].
	(anObject owner elements anySatisfy: [ :each |
			 ((each isKindOf: OPBPMNEndEventModel) or: [ each isKindOf: OPBPMNIntermediateEventModel ]) and: [
				 each type = OPBPMNNodeType EscalationThrow ] ]) ifTrue: [ ^ {  } ].
	^ { (self warningFor: anObject code: 'BE04' detail: 'should have pair Throw Escalation Intermediate/End Event in Sub-Process.') }
]
