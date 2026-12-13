"
Verifies per-theme caching, dark-theme luminance adaptation, alpha preservation, and icon provider routing for BPMN GUI icons.
"
Class {
	#name : 'OPBPMNIconsTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-BPMN-Tests-Icons',
	#package : 'OpenPonk-BPMN-Tests',
	#tag : 'Icons'
}

{ #category : 'helpers' }
OPBPMNIconsTest >> alphaValuesOf: aForm [

	| form32 width height values |
	form32 := aForm asFormOfDepth: 32.
	form32 unhibernate.
	width := form32 width.
	height := form32 height.
	values := ByteArray new: width * height.
	1 to: values size do: [ :index | values at: index put: ((form32 bits at: index) bitShift: -24) ].
	^ values
]

{ #category : 'helpers' }
OPBPMNIconsTest >> averageOpaqueLuminanceOf: aForm [

	| form32 bits opaqueCount luminanceSum |
	form32 := aForm asFormOfDepth: 32.
	form32 unhibernate.
	bits := form32 bits.
	opaqueCount := 0.
	luminanceSum := 0.0.
	1 to: bits size do: [ :index |
			| pixel alpha |
			pixel := bits at: index.
			alpha := pixel bitShift: -24.
			alpha > 16 ifTrue: [
					| red green blue |
					red := ((pixel bitShift: -16) bitAnd: 255) / 255.0.
					green := ((pixel bitShift: -8) bitAnd: 255) / 255.0.
					blue := (pixel bitAnd: 255) / 255.0.
					opaqueCount := opaqueCount + 1.
					luminanceSum := luminanceSum + (Color r: red g: green b: blue) luminance ] ].
	opaqueCount = 0 ifTrue: [ ^ 0.0 ].
	^ luminanceSum / opaqueCount
]

{ #category : 'helpers' }
OPBPMNIconsTest >> monochromeIconSelectors [

	^ #( #activity #activityManual #activityReceive #activityReceiveSquare #activitySend #activitySendSquare #activityService
	     #activityUser #dataInput16 #dataObject16 #dataOutput16 #dataStore16 #endEvent #eventCancel #eventCatchCompensation
	     #eventCompensationThrow #eventCondition #eventError #eventEscalation #eventEscalationThrow #eventLink #eventLinkThrow
	     #eventMultiple #eventMultipleThrow #eventParallelMultiple #eventSignal #eventSignalThrow #eventTerminate #eventTimer
	     #expandedSubprocess #gateway #gatewayComplex #gatewayEvent #gatewayExclusive #gatewayInclusive #gatewayParallel
	     #intermediateEvent #lane #markerAdhoc #markerCompensation #markerLoop #markerParallel #markerSequential #messageFlow
	     #pool #sequenceFlow #startEvent #subProcessCollapsed )
]

{ #category : 'helpers' }
OPBPMNIconsTest >> opaquePixelCountOf: aForm [

	| form32 bits opaqueCount |
	form32 := aForm asFormOfDepth: 32.
	form32 unhibernate.
	bits := form32 bits.
	opaqueCount := 0.
	1 to: bits size do: [ :index | ((bits at: index) bitShift: -24) > 16 ifTrue: [ opaqueCount := opaqueCount + 1 ] ].
	^ opaqueCount
]

{ #category : 'running' }
OPBPMNIconsTest >> tearDown [

	OPIcons resetIcons.
	super tearDown
]

{ #category : 'tests' }
OPBPMNIconsTest >> testActivityNoneReturnsCachedTransparentForm [

	| iconRegistry lightForm darkForm |
	iconRegistry := OPBPMNIcon current.
	lightForm := OPIconThemeAdapter useUITheme: PharoLightTheme new during: [
			             | firstForm secondForm |
			             OPIcons resetIcons.
			             firstForm := iconRegistry activityNone.
			             secondForm := iconRegistry activityNone.
			             self assert: firstForm isForm description: 'activityNone must return a Form in light mode'.
			             self assert: secondForm identicalTo: firstForm.
			             self assert: (self opaquePixelCountOf: firstForm) equals: 0.
			             firstForm ].

	darkForm := OPIconThemeAdapter useUITheme: PharoDarkTheme new during: [
			            | firstForm secondForm |
			            firstForm := iconRegistry activityNone.
			            secondForm := iconRegistry activityNone.
			            self assert: secondForm identicalTo: firstForm.
			            firstForm ].
	self assert: darkForm extent equals: lightForm extent.
	self assert: (self opaquePixelCountOf: darkForm) equals: 0
]

{ #category : 'tests' }
OPBPMNIconsTest >> testAllMonochromeIconsCachePerThemeAndAdaptInDarkThemes [

	| iconSelectors lightForms iconRegistry |
	iconSelectors := self monochromeIconSelectors.
	iconRegistry := OPBPMNIcon current.
	lightForms := Dictionary new.
	OPIconThemeAdapter useUITheme: PharoLightTheme new during: [
			OPIcons resetIcons.
			iconSelectors do: [ :selector |
					| firstForm secondForm |
					firstForm := iconRegistry perform: selector.
					secondForm := iconRegistry perform: selector.
					self assert: firstForm isForm description: (String streamContents: [ :stream |
								 stream nextPutAll: 'OPBPMNIcon>>#'.
								 stream nextPutAll: selector asString.
								 stream nextPutAll: ' must return a Form' ]).
					self assert: secondForm identicalTo: firstForm.
					lightForms at: selector put: firstForm ] ].

	{
		PharoDarkTheme new.
		DarkBlueTheme new } do: [ :darkTheme |
			OPIconThemeAdapter useUITheme: darkTheme during: [
					iconSelectors do: [ :selector |
							| lightForm darkForm cachedDarkForm lightAlphas darkAlphas |
							lightForm := lightForms at: selector.
							darkForm := iconRegistry perform: selector.
							cachedDarkForm := iconRegistry perform: selector.
							self assert: cachedDarkForm identicalTo: darkForm.
							self assert: darkForm extent equals: lightForm extent.
							lightAlphas := self alphaValuesOf: lightForm.
							darkAlphas := self alphaValuesOf: darkForm.
							1 to: lightAlphas size do: [ :index |
							(lightAlphas at: index) = 0 ifTrue: [ self assert: (darkAlphas at: index) equals: 0 ] ].
							self assert: (self averageOpaqueLuminanceOf: darkForm) > 0.65 description: (String streamContents: [ :stream |
										 stream nextPutAll: 'Dark-adapted OPBPMNIcon>>#'.
										 stream nextPutAll: selector asString.
										 stream nextPutAll: ' must achieve luminance above 0.65' ]) ] ] ].

	OPIconThemeAdapter useUITheme: PharoDarkTheme new during: [
			| beforeReset afterReset |
			beforeReset := iconRegistry activity.
			OPDiagramTheme announceThemeChanged.
			afterReset := iconRegistry activity.
			self deny: afterReset identicalTo: beforeReset ]
]

{ #category : 'tests' }
OPBPMNIconsTest >> testAnnotationViewModelAndPaletteAdaptSmallLeftFlushInDarkTheme [

	| palette diagramController annotationEntry |
	OPIconThemeAdapter useUITheme: PharoDarkTheme new during: [
			| viewModelIcon paletteIcon |
			viewModelIcon := OPBPMNAnnotationViewModel new icon.
			self
				assert: (self averageOpaqueLuminanceOf: viewModelIcon) > 0.65
				description: 'OPBPMNAnnotationViewModel>>#icon must adapt #smallLeftFlush in dark theme'.
			palette := OPPalette newApplication: OPApplication current.
			diagramController := OPBPMNDiagramController new.
			diagramController initializePalette: palette.
			annotationEntry := palette entries detect: [ :eachEntry | eachEntry label = 'Annotation' ].
			paletteIcon := annotationEntry icon.
			self
				assert: (self averageOpaqueLuminanceOf: paletteIcon) > 0.65
				description: 'BPMN Annotation palette entry must adapt #smallLeftFlush in dark theme' ]
]

{ #category : 'tests' }
OPBPMNIconsTest >> testInheritsFromOPIconsAndBPMNIconsResolvesThroughIconProvider [

	| provider lightIcon |
	self assert: OPBPMNIcon superclass identicalTo: OPIcons.
	self assert: OPBPMNIcons superclass identicalTo: OPIcons.
	self assertCollection: OPBPMNIcons iconSelectors hasSameElements: #( #accessLink16Icon ).

	lightIcon := OPIconThemeAdapter useUITheme: PharoLightTheme new during: [
			             | firstIcon |
			             OPIcons resetIcons.
			             firstIcon := OPBPMNIcons accessLink16Icon.
			             self assert: OPBPMNIcons accessLink16Icon identicalTo: firstIcon.
			             firstIcon ].

	provider := OPIconProvider new.
	OPIconThemeAdapter useUITheme: PharoDarkTheme new during: [
			| darkIcon cachedDarkIcon |
			darkIcon := OPBPMNIcons accessLink16Icon.
			cachedDarkIcon := OPBPMNIcons accessLink16Icon.
			self assert: cachedDarkIcon identicalTo: darkIcon.
			self assert: darkIcon extent equals: lightIcon extent.
			self
				assert: (self averageOpaqueLuminanceOf: darkIcon) > 0.65
				description: 'Dark-adapted OPBPMNIcons>>#accessLink16Icon must achieve luminance above 0.65'.
			self
				assert: (provider iconNamed: #accessLink16Icon ifAbsent: [ nil ]) isForm
				description: 'OPIconProvider must resolve accessLink16Icon' ]
]

{ #category : 'tests' }
OPBPMNIconsTest >> testLogoAdaptsDarkStrokesAndDoesNotShadowCoreLogo [

	| iconRegistry lightLogo provider |
	iconRegistry := OPBPMNIcon current.
	lightLogo := OPIconThemeAdapter useUITheme: PharoLightTheme new during: [
			             | firstLogo secondLogo |
			             OPIcons resetIcons.
			             firstLogo := iconRegistry logo.
			             secondLogo := iconRegistry logo.
			             self assert: secondLogo identicalTo: firstLogo.
			             firstLogo ].

	{
		PharoDarkTheme new.
		DarkBlueTheme new } do: [ :darkTheme |
			OPIconThemeAdapter useUITheme: darkTheme during: [
					| darkLogo cachedDarkLogo |
					darkLogo := iconRegistry logo.
					cachedDarkLogo := iconRegistry logo.
					self assert: cachedDarkLogo identicalTo: darkLogo.
					self assert: darkLogo extent equals: lightLogo extent.
					self
						assert: (self averageOpaqueLuminanceOf: darkLogo) > 0.60
						description: 'Dark-adapted BPMN logo must lift dark strokes above 0.60 luminance' ] ].

	provider := OPIconProvider new.
	OPIconThemeAdapter
		useUITheme: PharoLightTheme new
		during: [ self assert: (provider iconNamed: #logo ifAbsent: [ nil ]) identicalTo: OPCoreIcons logo ]
]
