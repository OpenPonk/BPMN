"
I render a BPMN Start Event as a Roassal shape, drawing a single thin-bordered circle to signify the starting point of a process.
"
Class {
	#name : 'OPBPMNStartEventShape',
	#superclass : 'OPBPMNEventShape',
	#instVars : [
		'border'
	],
	#category : 'OpenPonk-BPMN-DiagramElements',
	#package : 'OpenPonk-BPMN',
	#tag : 'DiagramElements'
}

{ #category : 'connecting' }
OPBPMNStartEventShape >> createBorder [

	self modelElement
		ifNil: [
				border := RSBorder new
					          dashArray: #( 1 0 );
					          color: self renderedBorderColor ]
		ifNotNil: [
				border dashArray: (self modelElement isNonInterrupting
						 ifTrue: [ #( 11 10 ) ]
						 ifFalse: [ #( 1 0 ) ]) ]
]

{ #category : 'connecting' }
OPBPMNStartEventShape >> createRoassalShape [

	border color: self renderedBorderColor.
	^ RSCircle new
		  size: 44;
		  border: border;
		  yourself
]

{ #category : 'rendering' }
OPBPMNStartEventShape >> createTypeIconShape [
	self modelElement ifNil: [ ^ OPBPMNRoassalIconFactory emptyIcon ].
	^ OPBPMNRoassalIconFactory startEventIconForType: self modelElement type
]

{ #category : 'initialization' }
OPBPMNStartEventShape >> initialize [
	super initialize.
	self createBorder.
	
]

{ #category : 'rendering' }
OPBPMNStartEventShape >> updateBorderColorFromTheme [

	border ifNotNil: [ border color: self renderedBorderColor ].
	super updateBorderColorFromTheme
]

{ #category : 'rendering' }
OPBPMNStartEventShape >> updateRenderFromModel [

	self withBaseAppearanceUpdateDo: [ self createBorder ].
	super updateRenderFromModel
]
