"
Verifies theme-aware stroke, fill, and canonical color adaptation for vector shapes built by the BPMN Roassal icon factory across light and dark diagram themes.
"
Class {
	#name : 'OPBPMNRoassalIconFactoryTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-BPMN-Tests-DiagramElements',
	#package : 'OpenPonk-BPMN-Tests',
	#tag : 'DiagramElements'
}

{ #category : 'tests' }
OPBPMNRoassalIconFactoryTest >> testActivityIconsAdaptToLightAndDarkThemes [

	self themesToTest do: [ :theme |
			OPDiagramTheme use: theme during: [
					| manualChildren userChildren serviceChildren receiveChildren sendChildren |
					self assertEmpty: (OPBPMNRoassalIconFactory activityIconForType: OPBPMNNodeType None) shapes.

					manualChildren := self visibleChildrenOf: (OPBPMNRoassalIconFactory activityIconForType: OPBPMNNodeType Manual).
					self assert: manualChildren first color equals: theme surfaceColor.
					manualChildren do: [ :eachShape | self assert: eachShape border color equals: theme inkColor ].

					userChildren := self visibleChildrenOf: (OPBPMNRoassalIconFactory activityIconForType: OPBPMNNodeType User).
					self assert: userChildren first color equals: theme surfaceColor.
					self assert: userChildren first border color equals: theme inkColor.
					self assert: userChildren fourth color equals: theme surfaceColor.
					self assert: userChildren last color equals: theme inkColor.

					serviceChildren := self visibleChildrenOf: (OPBPMNRoassalIconFactory activityIconForType: OPBPMNNodeType Service).
					serviceChildren do: [ :eachShape |
							self assert: eachShape color equals: theme surfaceColor.
							self assert: eachShape border color equals: theme inkColor ].

					receiveChildren := self visibleChildrenOf: (OPBPMNRoassalIconFactory activityIconForType: OPBPMNNodeType Receive).
					self assert: receiveChildren first color equals: theme surfaceColor.
					self assert: receiveChildren first border color equals: theme inkColor.
					self assert: receiveChildren second border color equals: theme inkColor.

					sendChildren := self visibleChildrenOf: (OPBPMNRoassalIconFactory activityIconForType: OPBPMNNodeType Send).
					self assert: sendChildren first color equals: theme inkColor.
					self assert: sendChildren first border color equals: theme inkColor.
					self assert: sendChildren second border color equals: theme surfaceColor ] ].

	self should: [ OPBPMNRoassalIconFactory activityIconForType: #unknown ] raise: OPBPMNUnknownNodeTypeError
]

{ #category : 'tests' }
OPBPMNRoassalIconFactoryTest >> testDataObjectIconsAdaptDefaultAndExplicitColorsToThemes [

	| canonicalFill canonicalBorder |
	canonicalFill := Color fromHexString: 'bce2fe'.
	canonicalBorder := Color r: 0.0 g: 0.1 b: 0.4.

	self themesToTest do: [ :theme |
			OPDiagramTheme use: theme during: [
					| defaultPage inputChildren outputChildren customStoreChildren |
					defaultPage := self visibleChildrenOf:
						               (OPBPMNRoassalIconFactory
							                dataObjectIconForType: OPBPMNNodeType DataObject
							                fillColor: Color transparent
							                borderColor: nil).
					self assert: defaultPage first color equals: theme surfaceColor.
					self assert: defaultPage first border color equals: theme inkColor.

					inputChildren := self visibleChildrenOf:
						                 (OPBPMNRoassalIconFactory
							                  dataObjectIconForType: OPBPMNNodeType DataInput
							                  fillColor: nil
							                  borderColor: Color transparent).
					self assert: inputChildren first color equals: theme surfaceColor.
					self assert: inputChildren third color equals: theme surfaceColor.
					self assert: inputChildren third border color equals: theme inkColor.

					outputChildren := self visibleChildrenOf:
						                  (OPBPMNRoassalIconFactory
							                   dataObjectIconForType: OPBPMNNodeType DataOutput
							                   fillColor: canonicalFill
							                   borderColor: canonicalBorder).
					self assert: outputChildren first color equals: (theme adaptFillColor: canonicalFill).
					self assert: outputChildren first border color equals: (theme adaptStrokeColor: canonicalBorder).
					self assert: outputChildren third color equals: (theme adaptStrokeColor: canonicalBorder).

					customStoreChildren := self visibleChildrenOf:
						                       (OPBPMNRoassalIconFactory
							                        dataObjectIconForType: OPBPMNNodeType DataStore
							                        fillColor: canonicalFill
							                        borderColor: canonicalBorder).
					self assert: customStoreChildren first color equals: (theme adaptFillColor: canonicalFill).
					self assert: customStoreChildren first border color equals: (theme adaptStrokeColor: canonicalBorder).
					self assert: customStoreChildren fourth color equals: (theme adaptFillColor: canonicalFill) ] ].

	self
		should: [ OPBPMNRoassalIconFactory dataObjectIconForType: #unknown fillColor: nil borderColor: nil ]
		raise: OPBPMNUnknownNodeTypeError
]

{ #category : 'tests' }
OPBPMNRoassalIconFactoryTest >> testGatewayIconsAdaptToThemes [

	self themesToTest do: [ :theme |
			OPDiagramTheme use: theme during: [
					| inclusiveShape eventChildren |
					self assertEmpty: (OPBPMNRoassalIconFactory gatewayIconForType: OPBPMNNodeType ExclusiveEmpty) shapes.

					{
						OPBPMNNodeType Parallel.
						OPBPMNNodeType Exclusive.
						OPBPMNNodeType Complex } do: [ :gatewayType |
							(self visibleChildrenOf: (OPBPMNRoassalIconFactory gatewayIconForType: gatewayType)) do: [ :eachLine |
								self assert: eachLine border color equals: theme inkColor ] ].

					inclusiveShape := (self visibleChildrenOf: (OPBPMNRoassalIconFactory gatewayIconForType: OPBPMNNodeType Inclusive)) first.
					self assert: inclusiveShape color equals: Color transparent.
					self assert: inclusiveShape border color equals: theme inkColor.

					eventChildren := self visibleChildrenOf: (OPBPMNRoassalIconFactory gatewayIconForType: OPBPMNNodeType Eventbased).
					eventChildren do: [ :eachShape |
							self assert: eachShape color equals: Color transparent.
							self assert: eachShape border color equals: theme inkColor ] ] ].

	self should: [ OPBPMNRoassalIconFactory gatewayIconForType: #unknown ] raise: OPBPMNUnknownNodeTypeError
]

{ #category : 'tests' }
OPBPMNRoassalIconFactoryTest >> testIntermediateAndEndEventIconsAdaptToThemes [

	self themesToTest do: [ :theme |
			OPDiagramTheme use: theme during: [
					| terminateShape |
					self assertEmpty: (OPBPMNRoassalIconFactory intermediateEventIconForType: OPBPMNNodeType None) shapes.
					self assertEmpty: (OPBPMNRoassalIconFactory endEventIconForType: OPBPMNNodeType None) shapes.

					{
						OPBPMNNodeType Link.
						OPBPMNNodeType Receive.
						OPBPMNNodeType Timer.
						OPBPMNNodeType Conditional.
						OPBPMNNodeType Escalation.
						OPBPMNNodeType Compensation.
						OPBPMNNodeType Signal.
						OPBPMNNodeType Multiple.
						OPBPMNNodeType ParallelMultiple } do: [ :eventType |
							| children |
							children := self visibleChildrenOf: (OPBPMNRoassalIconFactory intermediateEventIconForType: eventType).
							self assert: children first color equals: theme surfaceColor.
							self assert: children first border color equals: theme inkColor ].

					{
						OPBPMNNodeType Send.
						OPBPMNNodeType EscalationThrow.
						OPBPMNNodeType LinkThrow.
						OPBPMNNodeType CompensationThrow.
						OPBPMNNodeType SignalThrow.
						OPBPMNNodeType MultipleThrow } do: [ :eventType |
							| children |
							children := self visibleChildrenOf: (OPBPMNRoassalIconFactory intermediateEventIconForType: eventType).
							self assert: children first color equals: theme inkColor.
							self assert: children first border color equals: theme inkColor ].

					{
						OPBPMNNodeType Send.
						OPBPMNNodeType EscalationThrow.
						OPBPMNNodeType Error.
						OPBPMNNodeType Cancel.
						OPBPMNNodeType CompensationThrow.
						OPBPMNNodeType SignalThrow.
						OPBPMNNodeType MultipleThrow } do: [ :eventType |
							| children |
							children := self visibleChildrenOf: (OPBPMNRoassalIconFactory endEventIconForType: eventType).
							self assert: children first color equals: theme inkColor.
							self assert: children first border color equals: theme inkColor ].

					terminateShape := (self visibleChildrenOf: (OPBPMNRoassalIconFactory endEventIconForType: OPBPMNNodeType Terminate)) first.
					self assert: terminateShape color equals: theme inkColor.
					self assert: terminateShape border color equals: theme inkColor ] ].

	self should: [ OPBPMNRoassalIconFactory intermediateEventIconForType: #unknown ] raise: OPBPMNUnknownNodeTypeError.
	self should: [ OPBPMNRoassalIconFactory endEventIconForType: #unknown ] raise: OPBPMNUnknownNodeTypeError
]

{ #category : 'tests' }
OPBPMNRoassalIconFactoryTest >> testStartAndBoundaryEventIconsAdaptToThemes [

	self themesToTest do: [ :theme |
			OPDiagramTheme use: theme during: [
					| timerChildren conditionChildren |
					self assertEmpty: (OPBPMNRoassalIconFactory startEventIconForType: OPBPMNNodeType None) shapes.

					{
						OPBPMNNodeType Receive.
						OPBPMNNodeType Escalation.
						OPBPMNNodeType Error.
						OPBPMNNodeType Compensation.
						OPBPMNNodeType Signal.
						OPBPMNNodeType Multiple.
						OPBPMNNodeType ParallelMultiple } do: [ :eventType |
							| children |
							children := self visibleChildrenOf: (OPBPMNRoassalIconFactory startEventIconForType: eventType).
							self assert: children first color equals: theme surfaceColor.
							self assert: children first border color equals: theme inkColor ].

					{
						OPBPMNNodeType Receive.
						OPBPMNNodeType Cancel.
						OPBPMNNodeType CatchCompensation.
						OPBPMNNodeType Escalation.
						OPBPMNNodeType Error.
						OPBPMNNodeType Signal.
						OPBPMNNodeType Multiple.
						OPBPMNNodeType ParallelMultiple.
						OPBPMNNodeType Timer.
						OPBPMNNodeType Conditional } do: [ :eventType |
							| children |
							children := self visibleChildrenOf: (OPBPMNRoassalIconFactory boundaryEventIconForType: eventType).
							self assert: children first color equals: theme surfaceColor.
							self assert: children first border color equals: theme inkColor ].

					timerChildren := self visibleChildrenOf: (OPBPMNRoassalIconFactory startEventIconForType: OPBPMNNodeType Timer).
					self assert: timerChildren first color equals: theme surfaceColor.
					timerChildren do: [ :eachShape | self assert: eachShape border color equals: theme inkColor ].

					conditionChildren := self visibleChildrenOf: (OPBPMNRoassalIconFactory startEventIconForType: OPBPMNNodeType Conditional).
					self assert: conditionChildren first color equals: theme surfaceColor.
					conditionChildren do: [ :eachShape | self assert: eachShape border color equals: theme inkColor ] ] ].

	self should: [ OPBPMNRoassalIconFactory startEventIconForType: #unknown ] raise: OPBPMNUnknownNodeTypeError.
	self should: [ OPBPMNRoassalIconFactory boundaryEventIconForType: #unknown ] raise: OPBPMNUnknownNodeTypeError
]

{ #category : 'tests' }
OPBPMNRoassalIconFactoryTest >> testSubProcessMarkersAdaptToThemes [

	self themesToTest do: [ :theme |
			OPDiagramTheme use: theme during: [
					| compensationChildren subProcessChildren |
					self assertEmpty: (OPBPMNRoassalIconFactory subProcessMarkerForType: OPBPMNNodeType None) shapes.

					{
						OPBPMNNodeType MarkerParallel.
						OPBPMNNodeType MarkerSequential.
						OPBPMNNodeType MarkerLoop.
						OPBPMNNodeType MarkerAdhoc } do: [ :markerType |
							(self visibleChildrenOf: (OPBPMNRoassalIconFactory subProcessMarkerForType: markerType)) do: [ :eachShape |
								self assert: eachShape border color equals: theme inkColor ] ].

					compensationChildren := self visibleChildrenOf:
						                        (OPBPMNRoassalIconFactory subProcessMarkerForType: OPBPMNNodeType MarkerCompensation).
					compensationChildren do: [ :eachTriangle |
							self assert: eachTriangle color equals: theme surfaceColor.
							self assert: eachTriangle border color equals: theme inkColor ].

					subProcessChildren := self visibleChildrenOf: OPBPMNRoassalIconFactory markerSubProcess.
					self assert: subProcessChildren first color equals: theme surfaceColor.
					subProcessChildren do: [ :eachShape | self assert: eachShape border color equals: theme inkColor ] ] ].

	self should: [ OPBPMNRoassalIconFactory subProcessMarkerForType: #unknown ] raise: OPBPMNUnknownNodeTypeError
]

{ #category : 'helpers' }
OPBPMNRoassalIconFactoryTest >> themesToTest [

	^ {
		  OPDiagramTheme light.
		  OPDiagramTheme dark.
		  (OPDiagramTheme forUITheme: DarkBlueTheme new) }
]

{ #category : 'helpers' }
OPBPMNRoassalIconFactoryTest >> visibleChildrenOf: aComposite [

	^ aComposite shapes allButFirst
]
