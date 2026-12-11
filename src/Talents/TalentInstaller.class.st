"
I add talents (traits) to single objects and remove them, without changing the class of other instances.

To add a talent to an object, I create an anonymous subclass of its class that uses the talent, copy the object into an instance of that subclass, and make the old object `becomeForward:` the copy. Removing a talent does the same with the remaining talents, or with the original class when none is left. `Class>>#addTrait:` does the same for a class that I created, such as one answered by `Class>>#copyWithTrait:`.

The messages of `Object` and `Class` in the `*Talents` protocol send their work to my unique instance.

## Implementation Notes

- Objects with the same original class and the same talents share one anonymous class: `TalentInstaller>>#extendClass:with:` looks it up before creating one.
- The anonymous classes are registered as users of their traits. Before a class is replaced or forgotten, `TalentInstaller>>#unregisterFromTraits:` removes it from them: a stale user breaks the trait when it changes or is removed.
- `becomeForward:copyHash:` gives the new class the hash of the old one, so the hashed collections holding the new class must be rehashed after it.
- `TalentInstaller class>>#reset` forgets the unique instance and unregisters its anonymous classes from their traits. The objects that still have talents keep their anonymous class, but the next unique instance does not know it, so these talents can no longer be removed.

## Variables

### Instance variables

- **talentedClasses** (`WeakKeyDictionary` of anonymous class -> `TaAbstractComposition`): the anonymous classes I created, with the talents each one uses.

### Class instance variables

- **uniqueInstance** (`TalentInstaller`): the instance used by the `*Talents` messages. It is `nil` until first used and after `TalentInstaller class>>#reset`.
"
Class {
	#name : 'TalentInstaller',
	#superclass : 'Object',
	#instVars : [
		'talentedClasses'
	],
	#classInstVars : [
		'uniqueInstance'
	],
	#category : 'Talents-Installer',
	#package : 'Talents',
	#tag : 'Installer'
}

{ #category : 'class initialization' }
TalentInstaller class >> reset [
	uniqueInstance ifNotNil: [ :installer |
		installer
			unregisterTalentedClasses;
			unsubscribe ].
	uniqueInstance := nil.
]

{ #category : 'accessing' }
TalentInstaller class >> uniqueInstance [
	^ uniqueInstance ifNil: [ uniqueInstance := self new ]
]

{ #category : 'public API' }
TalentInstaller >> addTalent: aClass toObject: anObject [
	| newObject |
	newObject := self doCopyObject: anObject withTalent: aClass.
	anObject becomeForward: newObject copyHash: true.
	^ newObject
]

{ #category : 'public API' }
TalentInstaller >> addTrait: aTrait toClass: aClass [

	| traitedClass |
	"The new class is a subclass of the original class. If aClass is the original class, it would become its own superclass"
	(talentedClasses includesKey: aClass) ifFalse: [ ^ self error: 'Talents can only add a trait to a class it created. Use copyWithTrait: instead' ].

	traitedClass := self doCopyClass: aClass withTrait: aTrait asTraitComposition.
	self copyClassSideStateOf: aClass to: traitedClass.
	self migrateInstancesOf: aClass to: traitedClass.
	self unregisterFromTraits: aClass.
	talentedClasses removeKey: aClass ifAbsent: [ ].
	aClass becomeForward: traitedClass copyHash: true.
	"The new class was registered with its own hash, and it now has the hash of aClass"
	talentedClasses rehash.
	traitedClass traitComposition allTraits do: [ :trait | trait users rehash ].
	^ traitedClass
]

{ #category : 'operations' }
TalentInstaller >> calculateNewTalentFor: aClass adding: aTalent [
	^ talentedClasses at: aClass ifPresent: [ :talent | talent + aTalent ] ifAbsent: [ aTalent ]
]

{ #category : 'operations' }
TalentInstaller >> calculateNewTalentFor: anObject removing: aTalent [
	^ talentedClasses at: anObject class ifPresent: [ :talent | talent without: aTalent ] ifAbsent: [ self error: 'The object has no talents' ]
]

{ #category : 'public API' }
TalentInstaller >> copyClass: aTargetClass withTrait: trait [
	^ self doCopyClass: aTargetClass withTrait: trait asTraitComposition
]

{ #category : 'operations' }
TalentInstaller >> copyClassSideStateOf: oldClass to: newClass [
	"Copy the values of the class-side variables. The slots defined by Class itself describe the class and are not copied."

	newClass class allSlots do: [ :newSlot |
		(Class hasSlotNamed: newSlot name) ifFalse: [ oldClass class slotNamed: newSlot name ifFound: [ :oldSlot | newSlot write: (oldSlot read: oldClass) to: newClass ] ] ]
]

{ #category : 'operations' }
TalentInstaller >> copyObject: oldObject withNewClass: newClass [
	| newObject |
	
	newObject := newClass isVariable
		ifTrue: [ newClass basicNew: oldObject size ]
		ifFalse: [ newClass basicNew ].

	newClass allSlots do: [ :newSlot | oldObject class slotNamed: newSlot name ifFound: [ :oldSlot | newSlot write: (oldSlot read: oldObject) to: newObject ] ].

	newClass isVariable
		ifTrue: [ 1 to: oldObject basicSize do: [ :offset | newObject basicAt: offset put: (oldObject basicAt: offset) ] ].


	^ newObject
]

{ #category : 'public API' }
TalentInstaller >> copyObject: anObject withTalent: aClass [
	^ (self doCopyObject: anObject withTalent: aClass)
		postCopy;
		yourself
]

{ #category : 'public API' }
TalentInstaller >> copyObject: anObject withoutTalent: aClass [
	^ (self doCopyObject: anObject withoutTalent: aClass)
		postCopy;
		yourself
]

{ #category : 'operations' }
TalentInstaller >> doCopyClass: aTargetClass withTrait: traitToAdd [
	| originalClass calculatedTalent |

	originalClass := self findOriginalClass: aTargetClass.
	calculatedTalent := self calculateNewTalentFor: aTargetClass adding: traitToAdd.
	
	^ self extendClass: originalClass with: calculatedTalent.
]

{ #category : 'operations' }
TalentInstaller >> doCopyObject: anObject withTalent: aTalent [
	| newObject newClass talentToAdd |

	talentToAdd := aTalent asTraitComposition.
	newClass := self doCopyClass: anObject class withTrait: talentToAdd.
	newObject := self copyObject: anObject withNewClass: newClass.
	self talent: talentToAdd addedTo: newObject.
	^ newObject
]

{ #category : 'operations' }
TalentInstaller >> doCopyObject: anObject withoutTalent: aClass [

	| originalClass newObject newClass calculatedTalent talentToRemove |
	talentToRemove := aClass asTraitComposition.

	originalClass := self findOriginalClass: anObject class.
	calculatedTalent := self calculateNewTalentFor: anObject removing: talentToRemove.

	newClass := calculatedTalent ifNil: [ originalClass ] ifNotNil: [ self extendClass: originalClass with: calculatedTalent ].

	newObject := self copyObject: anObject withNewClass: newClass.

	^ newObject
]

{ #category : 'operations' }
TalentInstaller >> extendClass: aClass with: aTalent [
	| newClass |
	talentedClasses associations 
		detect: [ :e | e key superclass = aClass and: [e value = aTalent] ] 
		ifFound: [ :e | ^ e key ] ifNone: [  ].

	newClass := Smalltalk anonymousClassInstaller make: [ :builder |
		builder
			superclass: aClass;
			traitComposition: aTalent;
			classTraitComposition: aTalent classComposition;
			layoutClass: aClass classLayout class ].
		
	talentedClasses at: newClass put: aTalent.
		
	^ newClass
]

{ #category : 'operations' }
TalentInstaller >> findOriginalClass: aClass [
	^ talentedClasses at: aClass ifPresent: [ aClass superclass ] ifAbsent: [ aClass ]
]

{ #category : 'initialization' }
TalentInstaller >> initialize [

	super initialize.
	talentedClasses := WeakKeyDictionary new
]

{ #category : 'operations' }
TalentInstaller >> migrateInstancesOf: oldClass to: newClass [
	"The instances of oldClass do not have room for the slots added by newClass, so they are replaced by copies."

	| instances |
	instances := oldClass allInstances asArray.
	instances elementsForwardIdentityTo: (instances collect: [ :instance | self copyObject: instance withNewClass: newClass ]) copyHash: true
]

{ #category : 'public API' }
TalentInstaller >> removeTalent: aClass fromObject: anObject [
	| newObject |
	newObject := self doCopyObject: anObject withoutTalent: aClass.
	anObject becomeForward: newObject copyHash: true.
	^ newObject
]

{ #category : 'operations' }
TalentInstaller >> talent: aTalent addedTo: anObject [

	aTalent initializeObject: anObject
]

{ #category : 'operations' }
TalentInstaller >> unregisterFromTraits: aClass [
	"The class is about to be replaced by another one or forgotten. If it stays registered as a user of its traits, they will try to update it, and the obsolete class can break them."

	aClass traitComposition allTraits do: [ :trait | trait removeUser: aClass ].
	aClass class traitComposition allTraits do: [ :trait | trait removeUser: aClass class ]
]

{ #category : 'operations' }
TalentInstaller >> unregisterTalentedClasses [
	talentedClasses keysDo: [ :class | self unregisterFromTraits: class ]
]

{ #category : 'events handling' }
TalentInstaller >> unsubscribe [
	SystemAnnouncer uniqueInstance unsubscribe: self.
]
