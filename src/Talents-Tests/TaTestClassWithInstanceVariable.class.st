Class {
	#name : #TaTestClassWithInstanceVariable,
	#superclass : #Object,
	#instVars : [
		'anInstanceVariable'
	],
	#category : #'Talents-Tests'
}

{ #category : #accessing }
TaTestClassWithInstanceVariable >> anInstanceVariable [
	^ anInstanceVariable
]

{ #category : #accessing }
TaTestClassWithInstanceVariable >> anInstanceVariable: anObject [
	anInstanceVariable := anObject
]
