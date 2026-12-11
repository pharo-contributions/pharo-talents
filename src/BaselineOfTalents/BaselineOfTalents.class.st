Class {
	#name : 'BaselineOfTalents',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfTalents',
	#package : 'BaselineOfTalents'
}

{ #category : 'baselines' }
BaselineOfTalents >> baseline: spec [
	<baseline>
	spec for: #common do: [ spec
		package: 'Talents';
		package: 'Talents-Tests' with: [ spec requires: #(Talents) ];

		group: 'core'
			with: #(Talents);
		group: 'test'
			with: #('Talents-Tests')
	].

	spec for: #( #'pharo9.x' #'pharo10.x' ) do: [ spec
		package: 'Talents-Pharo9-10' with: [ spec requires: #(Talents) ];
		package: 'Talents-Tests' with: [ spec requires: #('Talents-Pharo9-10') ];

		group: 'core'
			with: #('Talents-Pharo9-10')
	]
]
