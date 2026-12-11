# Talents for Pharo

<a href="https://www.pharo.org">
    <img alt="Pharo" src="https://img.shields.io/static/v1?style=for-the-badge&message=Pharo&color=3297d4&logo=Harbor&logoColor=FFFFFF&label=" />
</a>

[![CI](https://github.com/pharo-contributions/pharo-talents/actions/workflows/tests.yml/badge.svg)](https://github.com/pharo-contributions/pharo-talents/actions/workflows/tests.yml)

Talents add behavior and state to a single object at run time, without changing its class or the other instances of the class.

A talent is a regular Pharo trait. Talents reuses the traits of Pharo, so any trait or trait composition can be added to an object.

This is an implementation of the idea presented in [Ressia et al. "Talents: an environment for dynamically composing units of reuse"](https://scg.unibe.ch/archive/papers/Ress12eTalentsSPE.pdf).

- [Talents for Pharo](#talents-for-pharo)
	- [Installation](#installation)
	- [Adding and removing talents](#adding-and-removing-talents)
	- [Talents with state](#talents-with-state)
	- [Composing talents](#composing-talents)
	- [Adding traits to classes](#adding-traits-to-classes)
	- [How it works](#how-it-works)

## Installation

Talents works on Pharo 9 to 15.

```Smalltalk
Metacello new
	baseline: 'Talents';
	repository: 'github://pharo-contributions/pharo-talents:v4.0.0/src';
	load.
```

To depend on Talents in a baseline:

```Smalltalk
spec
	baseline: 'Talents'
	with: [ spec repository: 'github://pharo-contributions/pharo-talents:v4.0.0/src' ]
```

Replace `v4.0.0` by the [release of your choice](https://github.com/pharo-contributions/pharo-talents/releases) tag to depend on a fixed version.

## Adding and removing talents

The examples below use a trait `TGreeting` with an instance-side method `greeting` answering `'Hello'`.

`addTalent:` adds a talent to the receiver:

```Smalltalk
point := 3 @ 4.
point addTalent: TGreeting.
point greeting. "'Hello'"
(5 @ 6) respondsTo: #greeting. "false"
```

The object keeps its identity: every reference to it sees the talent. Its class becomes an anonymous subclass of its original class, so `point isKindOf: Point` is still true. The class-side methods of the trait are available on `point class`.

`removeTalent:` removes it again. If the object has other talents, they stay:

```Smalltalk
point removeTalent: TGreeting.
point respondsTo: #greeting. "false"
```

`copyWithTalent:` and `copyWithoutTalent:` do the same on a copy and leave the receiver unchanged:

```Smalltalk
talentedPoint := (7 @ 8) copyWithTalent: TGreeting.
plainPoint := talentedPoint copyWithoutTalent: TGreeting.
```

A talent is not copied into the object: when a method of the trait changes, the objects that have the talent use the new version.

## Talents with state

The slots of a trait are added to the object, and the values of its existing slots are kept.

A trait can define a method `initializeTalent`. It runs on the object when the talent is added. Adding another talent later does not run it again.

```Smalltalk
"TCounter has a slot count and the methods:
	initializeTalent
		count := 0

	increment
		count := count + 1

	count
		^ count"

point := 3 @ 4.
point addTalent: TCounter.
point increment; increment.
point count. "2"
```

Each trait of a composition can define its own `initializeTalent`: Pharo renames it to `initializeTalent_` followed by the name of the trait, so they do not clash.

## Composing talents

A talent can be any trait composition, built with the operators of Pharo traits. Adding several talents one after the other gives the same object as adding their sum.

| Operator | Example | Effect |
|---|---|---|
| `+` | `TGreeting + TCounter` | Both talents |
| `-` | `TCounter - { #increment }` | Without the listed methods |
| `@` | `TGreeting @ { #hello -> #greeting }` | Adds `hello` as another name of `greeting` |
| `@=` | `TGreeting asTraitComposition @= { #hello -> #greeting }` | Like `@`, and the methods of the talent that send `greeting` send `hello` instead |
| `@@` | `TCounter @@ { #count -> #total }` | Renames the slot `count` to `total`, also in the methods of the talent |

```Smalltalk
point addTalent: TGreeting @ { #hello -> #greeting }.
point hello. "'Hello'"
```

A trait does not understand `@=`: send it to `asTraitComposition` first. See `TaAbstractComposition` for the other operations.

## Adding traits to classes

`copyWithTrait:` answers an anonymous subclass of the receiver that uses the trait. The receiver does not change:

```Smalltalk
greetingPoint := Point copyWithTrait: TGreeting.
greetingPoint new greeting. "'Hello'"
```

`addTrait:` adds another trait to a class answered by `copyWithTrait:`. Its existing instances get the new trait, and the values of its class-side variables are kept:

```Smalltalk
greetingPoint addTrait: TCounter.
```

`addTrait:` only works on the classes created by Talents. On another class, such as `Point`, it signals an error. Use `copyWithTrait:` instead.

## How it works

`TalentInstaller` does the work behind these messages. To add a talent to an object, it creates an anonymous subclass of the object's class that uses the talent, copies the object into an instance of that subclass, and makes the object `becomeForward:` the copy. Objects with the same original class and the same talents share the same anonymous class.

On Pharo 9 and 10, the baseline also loads `Talents-Pharo9-10`, which fixes a bug of the traits of these versions that prevented `initializeTalent` from running.
