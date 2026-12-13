"
I render a BPMN End Event as a Roassal shape, drawing the standard thick-bordered circle to signify the termination of a process path.
"
Class {
	#name : 'OPBPMNEndEventShape',
	#superclass : 'OPBPMNEventShape',
	#category : 'OpenPonk-BPMN-DiagramElements',
	#package : 'OpenPonk-BPMN',
	#tag : 'DiagramElements'
}

{ #category : 'connecting' }
OPBPMNEndEventShape >> createRoassalShape [

	^ RSCircle new
		  size: 40;
		  border: (RSBorder new
				   color: self renderedBorderColor;
				   width: 5);
		  yourself
]

{ #category : 'rendering' }
OPBPMNEndEventShape >> createTypeIconShape [
	self modelElement ifNil: [ ^ OPBPMNRoassalIconFactory emptyIcon ].
	^ OPBPMNRoassalIconFactory endEventIconForType: self modelElement type
]
