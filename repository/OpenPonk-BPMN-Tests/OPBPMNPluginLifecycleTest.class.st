"
Verifies the initialization, registration, and shutdown lifecycle of the BPMN plugin.
"
Class {
	#name : 'OPBPMNPluginLifecycleTest',
	#superclass : 'OPAbstractPluginExampleLifecycleTest',
	#category : 'OpenPonk-BPMN-Tests-Plugin',
	#package : 'OpenPonk-BPMN-Tests',
	#tag : 'Plugin'
}

{ #category : 'accessing' }
OPBPMNPluginLifecycleTest class >> pluginClass [
	"Answers the OPPlugin class under test."
	^ OPBPMNPlugin
]

{ #category : 'tests' }
OPBPMNPluginLifecycleTest >> testPluginIconHasStandard16x16Extent [

	| iconForm |
	iconForm := self plugin icon.
	self assert: iconForm extent equals: 16 @ 16.
	self
		assert: ((iconForm asFormOfDepth: 32) colorAt: 0 @ 0) isTransparent
		description: 'BPMN plugin icon must have a transparent background'
]

{ #category : 'tests' }
OPBPMNPluginLifecycleTest >> testPluginRepositoryName [

	self assert: OPBPMNPlugin repositoryName equals: #BPMN
]
