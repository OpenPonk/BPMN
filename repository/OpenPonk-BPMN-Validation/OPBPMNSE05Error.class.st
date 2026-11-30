"
Validation rule verifying Start Event trigger and interrupting constraints, ensuring Error/Escalation/Compensation and non-interrupting start events appear only in sub-processes and interrupting-only types remain interrupting.
"
Class {
	#name : 'OPBPMNSE05Error',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNSE05Error class >> targetClass [

	^ OPBPMNStartEventModel
]

{ #category : 'validating' }
OPBPMNSE05Error >> validateObject: anObject inModel: aModelContext [

	| eventSubProcessOnlyTypes alwaysInterruptingStartTypes |
	alwaysInterruptingStartTypes := {
		                                OPBPMNNodeType Error.
		                                OPBPMNNodeType Compensation.
		                                OPBPMNNodeType None }.
	(anObject isNonInterrupting and: [ alwaysInterruptingStartTypes includes: anObject type ]) ifTrue: [
		^ { (self errorFor: anObject code: 'SE05' typedDetail: 'cannot be Non-Interrupting.') } ].
	(anObject owner isKindOf: OPBPMNSubProcessModel) ifTrue: [ ^ {  } ].
	eventSubProcessOnlyTypes := {
		                            OPBPMNNodeType Error.
		                            OPBPMNNodeType Escalation.
		                            OPBPMNNodeType Compensation }.
	((eventSubProcessOnlyTypes includes: anObject type) or: [ anObject isNonInterrupting ]) ifTrue: [
			^ { (self
				   errorFor: anObject
				   code: 'SE05'
				   detail: 'of Error/Escalation/Compensation or Non-Interrupting type can be used only in Sub-Process.') } ].
	^ {  }
]
