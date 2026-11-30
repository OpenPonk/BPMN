"
Validation rule ensuring that error, cancel, and compensation boundary events are always interrupting.
"
Class {
	#name : 'OPBPMNBE05ErrorNonInterrupting',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNBE05ErrorNonInterrupting class >> targetClass [

	^ OPBPMNBoundaryEventModel
]

{ #category : 'validating' }
OPBPMNBE05ErrorNonInterrupting >> validateObject: anObject inModel: aModelContext [

	| alwaysInterruptingTypes |
	anObject isNonInterrupting ifFalse: [ ^ {  } ].
	alwaysInterruptingTypes := {
		                           OPBPMNNodeType Error.
		                           OPBPMNNodeType Cancel.
		                           OPBPMNNodeType CatchCompensation.
		                           OPBPMNNodeType Compensation }.
	(alwaysInterruptingTypes includes: anObject type) ifFalse: [ ^ {  } ].
	^ { (self errorFor: anObject code: 'BE05' typedDetail: 'could not be Non-Interrupting.') }
]
