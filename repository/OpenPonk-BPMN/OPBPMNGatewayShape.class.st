"
I render a BPMN Gateway as a Roassal bound node, drawing the standard diamond shape and placing inner markers indicating the gateway type.
"
Class {
	#name : 'OPBPMNGatewayShape',
	#superclass : 'OPBPMNNodeShape',
	#category : 'OpenPonk-BPMN-DiagramElements',
	#package : 'OpenPonk-BPMN',
	#tag : 'DiagramElements'
}

{ #category : 'connecting' }
OPBPMNGatewayShape >> createRoassalShape [

	^ RSPolygon new
		  points: {
				  (0 @ 26).
				  (26 @ 0).
				  (0 @ -26).
				  (-26 @ 0) };
		  borderColor: self renderedBorderColor;
		  yourself
]

{ #category : 'rendering' }
OPBPMNGatewayShape >> createTypeIconShape [
	self modelElement ifNil: [ ^ OPBPMNRoassalIconFactory emptyIcon ].
	^ OPBPMNRoassalIconFactory gatewayIconForType: self modelElement type
]

{ #category : 'accessing' }
OPBPMNGatewayShape >> defaultFillColor [

	^ Color fromHexString: 'bce2fe'
]
