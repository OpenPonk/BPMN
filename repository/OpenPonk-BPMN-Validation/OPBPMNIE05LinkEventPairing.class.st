"
Validation rule checking pairing of intermediate link events within the same process or sub-process scope. Ensures each throwing link event matches a single catching link event with the same non-empty label, and each catching link event has at least one corresponding throwing link event.
"
Class {
	#name : 'OPBPMNIE05LinkEventPairing',
	#superclass : 'OPBPMNValidationRule',
	#category : 'OpenPonk-BPMN-Validation-Rules',
	#package : 'OpenPonk-BPMN-Validation',
	#tag : 'Rules'
}

{ #category : 'accessing' }
OPBPMNIE05LinkEventPairing class >> targetClass [

	^ OPBPMNIntermediateEventModel
]

{ #category : 'private' }
OPBPMNIE05LinkEventPairing >> scopeElementsFor: aNodeModel [

	| ownerNode enclosingScope |
	ownerNode := aNodeModel owner.
	ownerNode ifNil: [ ^ { aNodeModel } ].
	(ownerNode isKindOf: OPBPMNSubProcessModel) ifTrue: [ ^ ownerNode elements ].
	enclosingScope := aNodeModel enclosingPool.
	(enclosingScope isKindOf: OPBPMNPoolModel) ifTrue: [
			^ (enclosingScope elements reject: [ :eachChild | eachChild isKindOf: OPBPMNLaneModel ])
			  , (enclosingScope lanes flatCollect: [ :eachLane | eachLane elements ]) ].
	(enclosingScope isKindOf: OPBPMNModel) ifTrue: [ ^ enclosingScope nodes ].
	^ ownerNode elements
]

{ #category : 'validating' }
OPBPMNIE05LinkEventPairing >> validateObject: anObject inModel: aModelContext [

	| trimmedName scopeNodes matchingCatches matchingThrows |
	(anObject type = OPBPMNNodeType LinkThrow or: [ anObject type = OPBPMNNodeType Link ]) ifFalse: [ ^ {  } ].
	trimmedName := anObject name ifNil: [ '' ] ifNotNil: [ :rawName | rawName trimBoth ].
	trimmedName ifEmpty: [
		^ { (self errorFor: anObject code: 'IE05' detail: 'of Link type must have a non-empty name for pairing.') } ].
	scopeNodes := self scopeElementsFor: anObject.
	matchingCatches := scopeNodes select: [ :eachNode |
			                   (eachNode isKindOf: OPBPMNIntermediateEventModel) and: [
				                   eachNode type = OPBPMNNodeType Link and: [
					                   eachNode name isNotNil and: [ eachNode name trimBoth = trimmedName ] ] ] ].
	matchingThrows := scopeNodes select: [ :eachNode |
			                  (eachNode isKindOf: OPBPMNIntermediateEventModel) and: [
				                  eachNode type = OPBPMNNodeType LinkThrow and: [
					                  eachNode name isNotNil and: [ eachNode name trimBoth = trimmedName ] ] ] ].
	anObject type = OPBPMNNodeType LinkThrow ifTrue: [
			matchingCatches size = 1 ifTrue: [ ^ {  } ].
			^ { (self
				   errorFor: anObject
				   code: 'IE05'
				   detail: 'of LinkThrow type must have exactly one matching Catch Link Event in the same scope.') } ].
	(matchingThrows isNotEmpty and: [ matchingCatches size = 1 ]) ifTrue: [ ^ {  } ].
	^ { (self
		   errorFor: anObject
		   code: 'IE05'
		   detail: 'of Catch Link type must have a unique name and at least one matching Throw Link Event in the same scope.') }
]
