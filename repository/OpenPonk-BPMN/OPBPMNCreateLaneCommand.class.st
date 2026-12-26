"
Creation command for a BPMN lane that evacuates owned diagram elements back to the enclosing pool before detaching the lane render on undo when removing the last lane.
"
Class {
	#name : 'OPBPMNCreateLaneCommand',
	#superclass : 'OPCreateNodeCommand',
	#category : 'OpenPonk-BPMN-Commands',
	#package : 'OpenPonk-BPMN',
	#tag : 'Commands'
}

{ #category : 'executing' }
OPBPMNCreateLaneCommand >> undoDiagramElement [

	diagramElement evacuateOwnedElementsToPoolIfLastLane.
	super undoDiagramElement
]
