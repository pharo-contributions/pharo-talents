"
I am a class with one instance variable and its accessors, for the tests that add talents to a class with state of its own.

Talents that send `anInstanceVariable` use me to check that a talent can use the methods and state of the class it is added to.

## Variables

### Instance variables

- **anInstanceVariable** (`Object`): a value that the tests set and read through the talent.
"
Class {
	#name : 'TaTestClassWithInstanceVariable',
	#superclass : 'Object',
	#instVars : [
		'anInstanceVariable'
	],
	#category : 'Talents-Tests-Fixtures',
	#package : 'Talents-Tests',
	#tag : 'Fixtures'
}

{ #category : 'accessing' }
TaTestClassWithInstanceVariable >> anInstanceVariable [
	^ anInstanceVariable
]

{ #category : 'accessing' }
TaTestClassWithInstanceVariable >> anInstanceVariable: anObject [
	anInstanceVariable := anObject
]
