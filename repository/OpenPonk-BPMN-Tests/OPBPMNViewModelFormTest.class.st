"
Tests dynamic property form generation, field bindings, and validation for BPMN view models.
"
Class {
	#name : 'OPBPMNViewModelFormTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-BPMN-Tests-ViewModels',
	#package : 'OpenPonk-BPMN-Tests',
	#tag : 'ViewModels'
}

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testAbstractFlowViewModelIsAbstract [

	self
		assert: OPBPMNAbstractFlowViewModel isAbstract
		description: 'OPBPMNAbstractFlowViewModel is a base class and must report as abstract'
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testAbstractViewModelsReportModelClass [

	self assert: OPBPMNEdgeViewModel modelClass identicalTo: OPBPMNEdgeModel.
	self assert: OPBPMNSemanticNodeViewModel modelClass identicalTo: OPBPMNSemanticNodeModel
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testActivityViewModelBindsMultilineName [

	| model viewModel form |
	model := OPBPMNActivityModel new name: 'Process Task'.
	viewModel := OPBPMNActivityViewModel new model: model.
	form := OPPropertiesForm new.
	form viewModel: viewModel.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type #isCallActivity ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding.
			OPFormCheckboxBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextPresenter.
			SpDropListPresenter.
			SpCheckBoxPresenter }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testActivityViewModelRebuildsFormOnTypeChange [

	| model viewModel controller form |
	model := OPBPMNActivityModel new.
	model type: OPBPMNNodeType User.
	viewModel := OPBPMNActivityViewModel new model: model.
	controller := OPBPMNActivityController new viewModel: viewModel.

	form := OPPropertiesForm new.
	form viewModel: controller.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type #isCallActivity ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding.
			OPFormCheckboxBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextPresenter.
			SpDropListPresenter.
			SpCheckBoxPresenter }.

	controller propertyNamed: #type put: OPBPMNNodeType Service.
	self
		assert: (form bindings collect: #selector as: Array)
		equals: #( #name #type #isCallActivity #executableAttribute #executableAttributeValue ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding.
			OPFormCheckboxBinding.
			OPFormTextBinding.
			OPFormTextBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextPresenter.
			SpDropListPresenter.
			SpCheckBoxPresenter.
			SpTextInputFieldPresenter.
			SpTextInputFieldPresenter }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testActivityViewModelRebuildsFormOnUndo [

	| model viewModel controller form changeCmd |
	model := OPBPMNActivityModel new.
	model type: OPBPMNNodeType User.
	viewModel := OPBPMNActivityViewModel new model: model.
	controller := OPBPMNActivityController new viewModel: viewModel.

	form := OPPropertiesForm new.
	form viewModel: controller.

	changeCmd := OPPropertyChangeCommand
		             viewModel: controller
		             selector: #type
		             oldValue: OPBPMNNodeType User
		             newValue: OPBPMNNodeType Service.

	changeCmd execute.
	self
		assert: (form bindings collect: #selector as: Array)
		equals: #( #name #type #isCallActivity #executableAttribute #executableAttributeValue ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding.
			OPFormCheckboxBinding.
			OPFormTextBinding.
			OPFormTextBinding }.

	changeCmd undo.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type #isCallActivity ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding.
			OPFormCheckboxBinding }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testAllDropListBindingsDisplayStringForEveryItem [

	| cases |
	cases := {
		         (OPBPMNActivityViewModel -> (OPBPMNActivityModel new type: OPBPMNNodeType Service)).
		         (OPBPMNAssociationViewModel -> OPBPMNAssociationModel new).
		         (OPBPMNBoundaryEventViewModel -> (OPBPMNBoundaryEventModel new type: OPBPMNNodeType Timer)).
		         (OPBPMNCollapsedSubProcessViewModel -> OPBPMNCollapsedSubProcessModel new).
		         (OPBPMNDataObjectViewModel -> OPBPMNDataObjectModel new).
		         (OPBPMNEndEventViewModel -> (OPBPMNEndEventModel new type: OPBPMNNodeType Send)).
		         (OPBPMNFlowViewModel -> OPBPMNFlowModel new).
		         (OPBPMNGatewayViewModel -> OPBPMNGatewayModel new).
		         (OPBPMNIntermediateEventViewModel -> (OPBPMNIntermediateEventModel new type: OPBPMNNodeType Timer)).
		         (OPBPMNStartEventViewModel -> (OPBPMNStartEventModel new type: OPBPMNNodeType Timer)).
		         (OPBPMNSubProcessViewModel -> OPBPMNSubProcessModel new) }.
	cases do: [ :eachCase |
			| viewModel form dropListBindings |
			viewModel := eachCase key new model: eachCase value.
			form := OPPropertiesForm new.
			form viewModel: viewModel.
			dropListBindings := form bindings select: [ :eachBinding | eachBinding isKindOf: OPFormDropListBinding ].
			self denyEmpty: dropListBindings.
			dropListBindings do: [ :eachBinding |
					| dropList displayBlock |
					dropList := eachBinding presenter.
					displayBlock := dropList display.
					self denyEmpty: dropList items.
					dropList items do: [ :eachItem | self assert: (displayBlock value: eachItem) equals: eachItem asString ] ] ]
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testAnnotationViewModelBindsMultilineTextDeclaratively [

	| annotationModel annotationViewModel form |
	annotationModel := OPBPMNAnnotationModel new text: 'Review note'.
	annotationViewModel := OPBPMNAnnotationViewModel new model: annotationModel.
	form := OPPropertiesForm new.
	form viewModel: annotationViewModel.

	self assert: (form bindings collect: #selector as: Array) equals: #( #text ).
	self assert: (form bindings collect: #class as: Array) equals: { OPFormTextBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: { SpTextPresenter }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testAnnotationViewModelNameOfModelWithNilText [

	| annotationModel annotationViewModel |
	annotationModel := OPBPMNAnnotationModel new.
	annotationModel name: nil.
	annotationViewModel := OPBPMNAnnotationViewModel new model: annotationModel.
	self assert: annotationViewModel nameOfModel equals: ''
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testAnnotationViewModelReportsAssociationsAsChildrenModels [
	| annotationModel activityModel associationModel annotationViewModel reportedChildren |
	annotationModel := OPBPMNAnnotationModel new.
	activityModel := OPBPMNActivityModel new.
	associationModel := OPBPMNAssociationModel new
		source: annotationModel;
		target: activityModel;
		yourself.
	annotationModel addAssociation: associationModel.
	activityModel addAssociation: associationModel.
	annotationViewModel := OPBPMNAnnotationViewModel new model: annotationModel.
	reportedChildren := annotationViewModel childrenModels.
	self assertCollection: reportedChildren includesAll: { associationModel }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testAssociationViewModelBindsAssociationDirection [

	| model viewModel form |
	model := OPBPMNAssociationModel new.
	viewModel := OPBPMNAssociationViewModel new model: model.
	form := OPPropertiesForm new.
	form viewModel: viewModel.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #associationDirection ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextInputFieldPresenter.
			SpDropListPresenter }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testAssociationViewModelCreationPriorityExceedsFlows [

	| flowViewModel messageFlowViewModel associationViewModel |
	flowViewModel := OPBPMNFlowViewModel new.
	messageFlowViewModel := OPBPMNMessageFlowViewModel new.
	associationViewModel := OPBPMNAssociationViewModel new.

	self
		assert: associationViewModel creationPriority > flowViewModel creationPriority
		description: 'Association ViewModel priority must be higher than sequence flow priority'.
	self
		assert: associationViewModel creationPriority > messageFlowViewModel creationPriority
		description: 'Association ViewModel priority must be higher than message flow priority'
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testBoundaryEventViewModelBindsTypeAndIsNonInterrupting [

	| model viewModel form |
	model := OPBPMNBoundaryEventModel new.
	viewModel := OPBPMNBoundaryEventViewModel new model: model.
	form := OPPropertiesForm new.
	form viewModel: viewModel.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type #isNonInterrupting ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding.
			OPFormCheckboxBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextInputFieldPresenter.
			SpDropListPresenter.
			SpCheckBoxPresenter }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testCollapsedSubProcessViewModelBindsTypeAndIsCallActivity [

	| model viewModel form |
	model := OPBPMNCollapsedSubProcessModel new.
	viewModel := OPBPMNCollapsedSubProcessViewModel new model: model.
	form := OPPropertiesForm new.
	form viewModel: viewModel.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type #isCallActivity ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding.
			OPFormCheckboxBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextPresenter.
			SpDropListPresenter.
			SpCheckBoxPresenter }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testDataObjectViewModelBindsType [

	| model viewModel form |
	model := OPBPMNDataObjectModel new.
	viewModel := OPBPMNDataObjectViewModel new model: model.
	form := OPPropertiesForm new.
	form viewModel: viewModel.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextPresenter.
			SpDropListPresenter }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testEndEventViewModelBindsExecutableAttributesWhenSendType [

	| model viewModel controller form |
	model := OPBPMNEndEventModel new.
	model type: OPBPMNNodeType None.
	viewModel := OPBPMNEndEventViewModel new model: model.
	controller := OPBPMNEndEventController new viewModel: viewModel.
	form := OPPropertiesForm new.
	form viewModel: controller.

	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextInputFieldPresenter.
			SpDropListPresenter }.

	controller propertyNamed: #type put: OPBPMNNodeType Send.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type #executableAttribute #executableAttributeValue ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding.
			OPFormTextBinding.
			OPFormTextBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextInputFieldPresenter.
			SpDropListPresenter.
			SpTextInputFieldPresenter.
			SpTextInputFieldPresenter }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testFlowViewModelBindsType [

	| model viewModel form |
	model := OPBPMNFlowModel new.
	viewModel := OPBPMNFlowViewModel new model: model.
	form := OPPropertiesForm new.
	form viewModel: viewModel.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextInputFieldPresenter.
			SpDropListPresenter }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testGatewayViewModelBindsType [

	| model viewModel form |
	model := OPBPMNGatewayModel new.
	viewModel := OPBPMNGatewayViewModel new model: model.
	form := OPPropertiesForm new.
	form viewModel: viewModel.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextInputFieldPresenter.
			SpDropListPresenter }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testIntermediateEventViewModelBindsTimerAndSendFieldsConditionally [

	| model viewModel controller form changeCmd |
	model := OPBPMNIntermediateEventModel new.
	model type: OPBPMNNodeType None.
	viewModel := OPBPMNIntermediateEventViewModel new model: model.
	controller := OPBPMNIntermediateEventController new viewModel: viewModel.
	form := OPPropertiesForm new.
	form viewModel: controller.

	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type ).
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextInputFieldPresenter.
			SpDropListPresenter }.

	changeCmd := OPPropertyChangeCommand
		             viewModel: controller
		             selector: #type
		             oldValue: OPBPMNNodeType None
		             newValue: OPBPMNNodeType Timer.
	changeCmd execute.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type #timerType #timerValue ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding.
			OPFormDropListBinding.
			OPFormTextBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextInputFieldPresenter.
			SpDropListPresenter.
			SpDropListPresenter.
			SpTextInputFieldPresenter }.

	changeCmd undo.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type ).

	changeCmd := OPPropertyChangeCommand
		             viewModel: controller
		             selector: #type
		             oldValue: OPBPMNNodeType None
		             newValue: OPBPMNNodeType Send.
	changeCmd execute.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type #executableAttribute #executableAttributeValue ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding.
			OPFormTextBinding.
			OPFormTextBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextInputFieldPresenter.
			SpDropListPresenter.
			SpTextInputFieldPresenter.
			SpTextInputFieldPresenter }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testPoolViewModelAuxiliaryRemovalCommandsWithNilProjectController [

	| poolViewModel |
	poolViewModel := OPBPMNPoolViewModel new model: OPBPMNPoolModel new.
	self assertEmpty: (poolViewModel auxiliaryRemovalCommandsIn: nil)
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testPoolViewModelBindsNameOnly [

	| poolModel poolViewModel poolController form |
	poolModel := OPBPMNPoolModel new name: 'Corporate Pool'.
	poolViewModel := OPBPMNPoolViewModel new model: poolModel.
	poolController := OPBPMNPoolController new viewModel: poolViewModel.

	form := OPPropertiesForm new.
	form viewModel: poolController.

	self assert: (form bindings collect: #selector as: Array) equals: #( #name ).
	self assert: (form bindings collect: #class as: Array) equals: { OPFormTextBinding }.
	self
		assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array)
		equals: { SpTextInputFieldPresenter }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testSemanticNodeViewModelsProvideTypeIconsWithoutModelDependency [

	| viewModelClasses |
	viewModelClasses := {
		                    OPBPMNActivityViewModel.
		                    OPBPMNBoundaryEventViewModel.
		                    OPBPMNCollapsedSubProcessViewModel.
		                    OPBPMNDataObjectViewModel.
		                    OPBPMNEndEventViewModel.
		                    OPBPMNGatewayViewModel.
		                    OPBPMNIntermediateEventViewModel.
		                    OPBPMNStartEventViewModel.
		                    OPBPMNSubProcessViewModel }.
	viewModelClasses do: [ :eachViewModelClass |
			| viewModel form capturedDropList capturedItems iconBlock |
			viewModel := eachViewModelClass new.
			viewModel model: eachViewModelClass modelClass new.
			form := Mock new.
			capturedDropList := Mock new.
			capturedItems := #(  ).
			iconBlock := nil.
			(form stub bindDroplist: Any property: #type items: Any) will: [ :labelArg :propertyArg :itemsArg |
					capturedItems := itemsArg.
					capturedDropList ].
			(capturedDropList stub displayIcon: Any) will: [ :aBlock |
					iconBlock := aBlock.
					capturedDropList ].
			viewModel buildEditorForm: form.
			self denyEmpty: capturedItems.
			self deny: iconBlock identicalTo: nil.
			capturedItems do: [ :eachType |
					| icon expectedIcon |
					icon := iconBlock value: eachType.
					expectedIcon := viewModel typeIconFor: eachType.
					self assert: icon class identicalTo: Form.
					self assert: icon extent equals: expectedIcon extent.
					self deny: icon extent equals: 0 @ 0.
					self assert: icon depth equals: 32.
					self assert: icon bits equals: expectedIcon bits ] ]
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testSingleOwnerChildrenModelsForFlowAndNodeAssociations [

	| project projectController registry bpmnModel poolModel laneModel sourceTask targetTask annotationModel dataObjectModel flowModel annotationToFlow flowToAnnotation dataObjectToFlow flowToDataObject laneToAnnotation rootViewModel flowViewModel annotationViewModel dataObjectViewModel laneViewModel allChildren |
	bpmnModel := OPBPMNModel named: 'Tree Ownership'.
	poolModel := OPBPMNPoolModel new name: 'Pool'.
	laneModel := OPBPMNLaneModel new name: 'Lane'.
	sourceTask := OPBPMNActivityModel new name: 'Task A'.
	targetTask := OPBPMNActivityModel new name: 'Task B'.
	annotationModel := OPBPMNAnnotationModel new text: 'Note'.
	dataObjectModel := OPBPMNDataObjectModel new name: 'Order'.
	bpmnModel add: poolModel.
	poolModel addLane: laneModel.
	laneModel
		add: sourceTask;
		add: targetTask;
		add: annotationModel;
		add: dataObjectModel.
	flowModel := OPBPMNFlowModel from: sourceTask to: targetTask.
	sourceTask addFlow: flowModel.
	targetTask addFlow: flowModel.

	annotationToFlow := OPBPMNAssociationModel from: annotationModel to: flowModel.
	annotationModel addAssociation: annotationToFlow.
	flowModel addAssociation: annotationToFlow.

	flowToAnnotation := OPBPMNAssociationModel from: flowModel to: annotationModel.
	flowModel addAssociation: flowToAnnotation.
	annotationModel addAssociation: flowToAnnotation.

	dataObjectToFlow := OPBPMNAssociationModel from: dataObjectModel to: flowModel.
	dataObjectModel addAssociation: dataObjectToFlow.
	flowModel addAssociation: dataObjectToFlow.

	flowToDataObject := OPBPMNAssociationModel from: flowModel to: dataObjectModel.
	flowModel addAssociation: flowToDataObject.
	dataObjectModel addAssociation: flowToDataObject.

	laneToAnnotation := OPBPMNAssociationModel from: laneModel to: annotationModel.
	laneModel addAssociation: laneToAnnotation.
	annotationModel addAssociation: laneToAnnotation.

	project := OPProject named: 'BPMNOwnership'.
	project addModel: bpmnModel.
	projectController := OPProjectController forProject: project.
	registry := projectController viewModelRegistry.

	rootViewModel := registry viewModelFor: bpmnModel.
	flowViewModel := registry viewModelFor: flowModel.
	annotationViewModel := registry viewModelFor: annotationModel.
	dataObjectViewModel := registry viewModelFor: dataObjectModel.
	laneViewModel := registry viewModelFor: laneModel.

	self assertCollection: annotationViewModel childrenModels hasSameElements: { annotationToFlow }.
	self assertCollection: flowViewModel childrenModels hasSameElements: {
			flowToAnnotation.
			flowToDataObject }.
	self assertCollection: dataObjectViewModel childrenModels hasSameElements: { dataObjectToFlow }.
	self assertCollection: laneViewModel childrenModels includesAll: { laneToAnnotation }.
	self denyCollection: annotationViewModel childrenModels includesAny: {
			flowToAnnotation.
			laneToAnnotation }.

	self assert: (registry viewModelFor: annotationToFlow) parentViewModel identicalTo: annotationViewModel.
	self assert: (registry viewModelFor: flowToAnnotation) parentViewModel identicalTo: flowViewModel.
	self assert: (registry viewModelFor: dataObjectToFlow) parentViewModel identicalTo: dataObjectViewModel.
	self assert: (registry viewModelFor: flowToDataObject) parentViewModel identicalTo: flowViewModel.
	self assert: (registry viewModelFor: laneToAnnotation) parentViewModel identicalTo: laneViewModel.

	allChildren := rootViewModel allChildrenModels.
	self assertCollection: allChildren includesAll: {
			annotationToFlow.
			flowToAnnotation.
			dataObjectToFlow.
			flowToDataObject.
			laneToAnnotation }.
	self assert: allChildren asIdentitySet size equals: allChildren size
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testStartEventViewModelBindsTypeAndConditionalTimerFields [

	| model viewModel controller form |
	model := OPBPMNStartEventModel new.
	model type: OPBPMNNodeType None.
	viewModel := OPBPMNStartEventViewModel new model: model.
	controller := OPBPMNStartEventController new viewModel: viewModel.
	form := OPPropertiesForm new.
	form viewModel: controller.

	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type #isNonInterrupting ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding.
			OPFormCheckboxBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextInputFieldPresenter.
			SpDropListPresenter.
			SpCheckBoxPresenter }.

	controller propertyNamed: #type put: OPBPMNNodeType Timer.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type #isNonInterrupting #timerType #timerValue ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding.
			OPFormCheckboxBinding.
			OPFormDropListBinding.
			OPFormTextBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextInputFieldPresenter.
			SpDropListPresenter.
			SpCheckBoxPresenter.
			SpDropListPresenter.
			SpTextInputFieldPresenter }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testSubProcessAndBoundaryEventViewModelsBindAllProperties [

	| subModel subViewModel subForm boundaryModel boundaryViewModel boundaryController boundaryForm |
	subModel := OPBPMNSubProcessModel new name: 'Expanded'.
	subViewModel := OPBPMNSubProcessViewModel new model: subModel.
	subForm := OPPropertiesForm new.
	subForm viewModel: subViewModel.
	self assert: (subForm bindings collect: #selector as: Array) equals: #( #name #type ).
	self assert: (subForm bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding }.
	self assert: (subForm bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextPresenter.
			SpDropListPresenter }.

	boundaryModel := OPBPMNBoundaryEventModel new.
	boundaryModel type: OPBPMNNodeType Error.
	boundaryViewModel := OPBPMNBoundaryEventViewModel new model: boundaryModel.
	boundaryController := OPBPMNBoundaryEventController new viewModel: boundaryViewModel.
	boundaryForm := OPPropertiesForm new.
	boundaryForm viewModel: boundaryController.
	self assert: (boundaryForm bindings collect: #selector as: Array) equals: #( #name #type #isNonInterrupting ).
	self assert: (boundaryForm bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding.
			OPFormCheckboxBinding }.

	boundaryController propertyNamed: #type put: OPBPMNNodeType Timer.
	self
		assert: (boundaryForm bindings collect: #selector as: Array)
		equals: #( #name #type #isNonInterrupting #timerType #timerValue ).
	self assert: (boundaryForm bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding.
			OPFormCheckboxBinding.
			OPFormDropListBinding.
			OPFormTextBinding }.
	self assert: (boundaryForm bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextInputFieldPresenter.
			SpDropListPresenter.
			SpCheckBoxPresenter.
			SpDropListPresenter.
			SpTextInputFieldPresenter }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testSubProcessViewModelAllChildrenModelsAndInnerDependentElements [

	| project projectController registry subProcess nestedSubProcess innerTask externalAnnotation incomingAssociation subProcessViewModel innerTaskViewModel |
	subProcess := OPBPMNSubProcessModel new name: 'Outer SubProcess'.
	nestedSubProcess := OPBPMNSubProcessModel new name: 'Nested SubProcess'.
	innerTask := OPBPMNActivityModel new name: 'Deep Task'.
	nestedSubProcess add: innerTask.
	subProcess add: nestedSubProcess.

	externalAnnotation := OPBPMNAnnotationModel new text: 'Note'.
	incomingAssociation := OPBPMNAssociationModel new
		                       source: externalAnnotation;
		                       target: innerTask;
		                       yourself.
	externalAnnotation addAssociation: incomingAssociation.
	innerTask addAssociation: incomingAssociation.

	project := OPProject named: 'BPMNSubProcess'.
	projectController := OPProjectController forProject: project.
	registry := projectController viewModelRegistry.
	subProcessViewModel := registry viewModelFor: subProcess.
	innerTaskViewModel := registry viewModelFor: innerTask.

	self assertCollection: subProcessViewModel childrenModels hasSameElements: { nestedSubProcess }.
	self assertCollection: subProcessViewModel allChildrenModels hasSameElements: {
			nestedSubProcess.
			innerTask }.
	self assertCollection: innerTaskViewModel dependentElements includesAll: { incomingAssociation }
]

{ #category : 'tests' }
OPBPMNViewModelFormTest >> testSubProcessViewModelBindsMultilineName [

	| model viewModel form |
	model := OPBPMNSubProcessModel new name: 'SubProcess Node'.
	viewModel := OPBPMNSubProcessViewModel new model: model.
	form := OPPropertiesForm new.
	form viewModel: viewModel.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #type ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormDropListBinding }.
	self assert: (form bindings collect: [ :eachBinding | eachBinding presenter class ] as: Array) equals: {
			SpTextPresenter.
			SpDropListPresenter }
]
