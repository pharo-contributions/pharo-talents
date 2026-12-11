Class {
	#name : 'TaSimpleTalentTest',
	#superclass : 'TaAbstractTalentTest',
	#category : 'Talents-Tests-Tests',
	#package : 'Talents-Tests',
	#tag : 'Tests'
}

{ #category : 'tests-talents' }
TaSimpleTalentTest >> testAdding2SimpleTalent [
	| x t2 |
	x := Object new.
	x addTalent: taTestTalent.
	
	self assert: x someMessage equals: 42.
	self deny: (Object canUnderstand: #someMessage).
	
	t2 := self newTalent: #T2 with: #(someInstanceVariable).

	t2 compile: ' someInstanceVariable: aValue
		someInstanceVariable := aValue.
	'.
	
	t2 compile: ' someInstanceVariable
		^ someInstanceVariable.
	'.

	x addTalent: t2.
	
	self assert: x someMessage equals: 42.
	self deny: (Object canUnderstand: #someMessage).

	x someInstanceVariable: 23.

	self assert: x someInstanceVariable equals: 23.

]

{ #category : 'tests-traits' }
TaSimpleTalentTest >> testAdding2SimpleTrait [
	| x t2 traitedClass |
	traitedClass := Object copyWithTrait: taTestTalent.
	x := traitedClass new.
	
	self assert: x someMessage equals: 42.
	self deny: (Object canUnderstand: #someMessage).
	
	t2 := self newTalent: #T2 with: #(someInstanceVariable).

	t2 compile: ' someInstanceVariable: aValue
		someInstanceVariable := aValue.
	'.
	
	t2 compile: ' someInstanceVariable
		^ someInstanceVariable.
	'.

	traitedClass addTrait: t2.
	
	self assert: x someMessage equals: 42.
	self deny: (Object canUnderstand: #someMessage).

	x someInstanceVariable: 23.

	self assert: x someInstanceVariable equals: 23.

]

{ #category : 'tests-talents' }
TaSimpleTalentTest >> testAddingSimpleTalent [
	| x |
	x := Object new.
	x addTalent: taTestTalent.
	
	self assert: x someMessage equals: 42.
	self deny: (Object canUnderstand: #someMessage).
]

{ #category : 'tests-traits' }
TaSimpleTalentTest >> testAddingSimpleTrait [
	| x traitedClass |
	traitedClass := Object copyWithTrait: taTestTalent.
	x := traitedClass new.
	
	self assert: x someMessage equals: 42.
	self deny: (Object canUnderstand: #someMessage).
]

{ #category : 'tests-traits' }
TaSimpleTalentTest >> testAddingTraitKeepsTheClassSideState [

	| talent traitedClass |
	talent := self newTalent: #TaTalentWithAClassSideSlot with: #(  ) classSlots: #( aClassSideSlot ).
	traitedClass := TaTestClassWithInstanceVariable copyWithTrait: talent.
	traitedClass instVarNamed: #aClassSideSlot put: 42.

	traitedClass addTrait: taTestTalent.

	self assert: (traitedClass instVarNamed: #aClassSideSlot) equals: 42
]

{ #category : 'tests-traits' }
TaSimpleTalentTest >> testAddingTraitKeepsTheStateOfExistingInstances [

	| traitedClass x |
	traitedClass := TaTestClassWithInstanceVariable copyWithTrait: taTestTalent.
	x := traitedClass new.
	x anInstanceVariable: 23.

	traitedClass addTrait: taTalentWithASlot.

	self assert: x class identicalTo: traitedClass.
	self assert: x anInstanceVariable equals: 23.
	self assert: x anSlot isNil.
	x anSlot: 42.
	self assert: x anSlot equals: 42.
	self assert: x anInstanceVariable equals: 23
]

{ #category : 'tests-traits' }
TaSimpleTalentTest >> testAddingTraitToAClassNotCreatedByTalents [

	self should: [ TaTestClassWithInstanceVariable addTrait: taTestTalent ] raise: Error.

	self deny: TaTestClassWithInstanceVariable superclass identicalTo: TaTestClassWithInstanceVariable.
	self deny: (TaTestClassWithInstanceVariable canUnderstand: #someMessage)
]

{ #category : 'tests-talents' }
TaSimpleTalentTest >> testClassSideMethods [
	| x |
	x := TaTestClassWithInstanceVariable new.
	x anInstanceVariable: 23.
	
	x addTalent: taTalentWithClassSide.
	
	self assert: x class aClassMessage equals: 42.

]

{ #category : 'tests-traits' }
TaSimpleTalentTest >> testClassSideMethodsOfACopiedClass [

	| traitedClass |
	traitedClass := TaTestClassWithInstanceVariable copyWithTrait: taTalentWithClassSide.

	self assert: traitedClass aClassMessage equals: 42.
	self deny: (TaTestClassWithInstanceVariable class canUnderstand: #aClassMessage)
]

{ #category : 'tests-talents' }
TaSimpleTalentTest >> testCopyingObjectState [
	| x |
	x := TaTestClassWithInstanceVariable new.
	x anInstanceVariable: 23.
	
	x addTalent: taTestTalentUsingAMessageDefined.
	
	self assert: x anotherMessage equals: 23.

	self deny: (TaTestClassWithInstanceVariable canUnderstand: #anotherMessage).	

]
