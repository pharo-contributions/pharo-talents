Extension { #name : #TaCompositionElement }

{ #category : #'*Talents-Pharo9-10' }
TaCompositionElement >> needsRecompilation: aSelector [
	"We need to recompile if there is a supersend.
	The version of Pharo 9 and 10 sends innerClass >> aSelector, which signals NotFound for an aliased selector such as the initializeTalent_ selectors of Talents. The installation of the method then silently fails. This is the version of Pharo 11."

	^ innerClass
		  compiledMethodAt: aSelector
		  ifPresent: [ :aMethod | aMethod sendsToSuper or: [ super needsRecompilation: aSelector ] ]
		  ifAbsent: [ true ]
]
