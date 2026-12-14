"
I am an icon provider and cache for the BPMN plugin, supplying instantiated Form objects for OpenPonk's UI and palette based on the raw contents defined in OPBPMNIcon.
"
Class {
	#name : 'OPBPMNIcons',
	#superclass : 'OPIcons',
	#category : 'OpenPonk-BPMN-Icons',
	#package : 'OpenPonk-BPMN',
	#tag : 'Icons'
}

{ #category : 'accessing - icons' }
OPBPMNIcons class >> accessLink16Icon [

	^ self iconAt: #accessLink16Icon fromContents: self accessLink16IconContents contents2x: self accessLink16Icon2xContents
]

{ #category : 'private - contents' }
OPBPMNIcons class >> accessLink16Icon2xContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAA9UlEQVR4nO2UwQ2DMAxFk0n4
G5RRygbtJIRJ2g1glLIBTJL+pBUSl5Aggy88ybIvkV8cxdYocwmcIgDg4b1/sTTW2uc0TW/z
5xSBqqo808I8z0vfpTgSdQFoP0EKcQEAd6YbY+RNB+YkogJgc466ZxnhuJstCWkBR4GWZYQC
HQWcSSAtoDuBACjBVDM+W80D4gKl7BZA4m+XsFsgtd1K2HUooC4A7SeQIksAv691Y4y86cAs
xqYA2Jyj7llGOO5GUiJHwFGgZRmhQEcBZ4TIEdCdQACUYKoZWeu1hCyBI1kJQOhvl7ASkNpu
JawaqAtA+wk0uAS+L+CMIZqShLIAAAAASUVORK5CYII='
]

{ #category : 'private - contents' }
OPBPMNIcons class >> accessLink16IconContents [

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAvUlEQVR4nKWSAQ2DMBBFrw6Q
cBJAyZCAA3Aw5mAo2CRsSkDCl4CD7rcNhG0NFHjJz0+a3MvlUiMn2S1Q1YxVMx2A8YigtdZe
jTE3CtojArdBw9wpSNtAw9CDeXPoKQtSBTnX7rm2E5R8mkkSOJQSFsjInlkVqGrPEgAFK8qW
YGAJgJwV5U+g4WAKYGBvEhO8eLALD1akSGKCSkRKpsLPwWJ4gYa1a6ZLGVoyCb6+p+xgEmSs
hvHfk52MF5zhA6KVTxE3btewAAAAAElFTkSuQmCC'
]
