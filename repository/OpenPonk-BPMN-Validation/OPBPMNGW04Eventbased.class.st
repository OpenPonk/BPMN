"
Validation rule verifying structural constraints on Event-Based Gateways, including valid catching event or Receive Task targets without boundary events or mixed Receive types.
"
Class {
	#name : 'OPBPMNGW04Eventbased',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNGW04Eventbased class >> targetClass [

	^ OPBPMNGatewayModel
]

{ #category : 'validating' }
OPBPMNGW04Eventbased >> validateObject: anObject inModel: aModelContext [

	| outgoingSequenceFlows allowedEventTypes targetNodes hasInvalidTarget hasReceiveTask hasMessageEvent hasReceiveTaskWithBoundary |
	anObject type = OPBPMNNodeType Eventbased ifFalse: [ ^ {  } ].
	outgoingSequenceFlows := anObject outgoing select: [ :eachFlow | eachFlow isKindOf: OPBPMNFlowModel ].
	outgoingSequenceFlows ifEmpty: [ ^ {  } ].
	allowedEventTypes := {
		                     OPBPMNNodeType Receive.
		                     OPBPMNNodeType Timer.
		                     OPBPMNNodeType Conditional.
		                     OPBPMNNodeType Signal.
		                     OPBPMNNodeType Multiple.
		                     OPBPMNNodeType ParallelMultiple }.
	targetNodes := outgoingSequenceFlows collect: #target.
	hasInvalidTarget := targetNodes anySatisfy: [ :targetNode |
			                    ((targetNode isKindOf: OPBPMNIntermediateEventModel) and: [ allowedEventTypes includes: targetNode type ])
				                    not and: [
				                    ((targetNode isKindOf: OPBPMNActivityModel) and: [ targetNode type = OPBPMNNodeType Receive ]) not ] ].
	hasInvalidTarget ifTrue: [
		^ { (self
			   errorFor: anObject
			   code: 'GW04'
			   detail: 'can have on outgoing flows only Intermediate Catching Events or Receive Task.') } ].
	hasReceiveTask := targetNodes anySatisfy: [ :targetNode |
		                  (targetNode isKindOf: OPBPMNActivityModel) and: [ targetNode type = OPBPMNNodeType Receive ] ].
	hasMessageEvent := targetNodes anySatisfy: [ :targetNode |
		                   (targetNode isKindOf: OPBPMNIntermediateEventModel) and: [ targetNode type = OPBPMNNodeType Receive ] ].
	(hasReceiveTask and: [ hasMessageEvent ]) ifTrue: [
		^ { (self errorFor: anObject code: 'GW04' detail: 'cannot mix Receive Task and Message Intermediate Event on outgoing flows.') } ].
	hasReceiveTaskWithBoundary := targetNodes anySatisfy: [ :targetNode |
			                              (targetNode isKindOf: OPBPMNActivityModel) and: [
					                              targetNode type = OPBPMNNodeType Receive and: [
						                              targetNode elements anySatisfy: [ :eachChild | eachChild isKindOf: OPBPMNBoundaryEventModel ] ] ] ].
	hasReceiveTaskWithBoundary ifTrue: [
			^ { (self errorFor: anObject text: (String streamContents: [ :stream |
						    stream << '(GW04) Receive Task connected to '.
						    stream << anObject class name.
						    stream << ' cannot have attached Boundary Events.' ])) } ].
	^ {  }
]
