<!-- SPDX-License-Identifier: Apache-2.0 -->
# Symbols/SymbolEffects

Spec memo for the values of the `Symbols` module that `UIImageView` takes: the effect types, the
protocols that class them, and the options. No effect is drawn here.

State of this memo (2026-12-26): from the documentation, except where an item cites the oracle. The
values and equality it records are in the goldens of `Symbols/SymbolEffects`.

## Sources

Read 2026-12-26 from developer.apple.com in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`, at most one page per second. `S` stands
for `https://developer.apple.com/documentation/symbols`.

- S (the framework), S/symboleffect, the four other protocols, S/symboleffectoptions,
  S/symboleffectoptions/repeatbehavior, S/symboleffectconfiguration, the page of each effect type
  (with S/replacesymboleffect/magicreplace) and the page of each member listed there. The URL of each
  is in `api-docs/Symbols.json`.
- https://developer.apple.com/documentation/uikit/uisymboleffectcompletion-7qt7g and
  https://developer.apple.com/documentation/uikit/uisymboleffectcompletioncontext-swift.struct with
  its three properties.

## Protocols

- D1. `SymbolEffect` refines `Hashable` and `Sendable` and requires `configuration`, a
  `SymbolEffectConfiguration`. The configuration type has no documented member or initializer.
- D2. `DiscreteSymbolEffect` (a transient animation), `IndefiniteSymbolEffect` (lasts until disabled or
  removed), `ContentTransitionSymbolEffect` (between symbols) and `TransitionSymbolEffect` (in or out)
  list no requirement and do not refine `SymbolEffect`.
  The simulator's compiler calls the four marker protocols and rejects a conditional cast to them
  (oracle build diagnostic of `effect_classes_by_cast`), so no run-time test tells them apart.
- D3. The leading-dot names (`.bounce`, ...) are static properties on `SymbolEffect`, each available
  when `Self` is the type it returns.

## Effect types

No type has a public initializer in the documentation. Each modifier returns a value of the same type
(but `magic(fallback:)`).

| Type | Discrete | Indefinite | Content transition | Transition | Modifiers | iOS |
|---|---|---|---|---|---|---|
| `AutomaticSymbolEffect` | | | yes | yes | none | 17 |
| `BounceSymbolEffect` | yes | yes | | | `up` `down` `byLayer` `wholeSymbol` | 17 |
| `PulseSymbolEffect` | yes | yes | | | `byLayer` `wholeSymbol` | 17 |
| `VariableColorSymbolEffect` | yes | yes | | | `cumulative` `iterative` `reversing` `nonReversing` `hideInactiveLayers` `dimInactiveLayers` | 17 |
| `ScaleSymbolEffect` | | yes | | | `up` `down` `byLayer` `wholeSymbol` | 17 |
| `AppearSymbolEffect` | | yes | | yes | `up` `down` `byLayer` `wholeSymbol` | 17 |
| `DisappearSymbolEffect` | | yes | | yes | `up` `down` `byLayer` `wholeSymbol` | 17 |
| `ReplaceSymbolEffect` | | | yes | | `downUp` `offUp` `upUp` (static ones from 18) `byLayer` `wholeSymbol` `magic(fallback:)` | 17 |
| `ReplaceSymbolEffect.MagicReplace` | | | yes | | none | 18 |
| `BreatheSymbolEffect` | yes | yes | | | `plain` `pulse` `byLayer` `wholeSymbol` | 18 |
| `RotateSymbolEffect` | yes | yes | | | `clockwise` `counterClockwise` `byLayer` `wholeSymbol` | 18 |
| `WiggleSymbolEffect` | yes | yes | | | `clockwise` `counterClockwise` `up` `down` `left` `right` `forward` `backward` `custom(angle:)` `byLayer` `wholeSymbol` | 18 |
| `DrawOnSymbolEffect` | | yes | | yes | `individually` `byLayer` `wholeSymbol` | 26 |
| `DrawOffSymbolEffect` | | yes | | yes | `reversed` `nonReversed` `individually` `byLayer` `wholeSymbol` | 26 |

Every type is `Equatable`, `Hashable` and `Sendable`. No type is discrete without being indefinite.

- D4. The page of `cumulative` says it cancels the iterative variant, and that of `iterative` that it
  cancels the cumulative one. No other page says how two modifiers combine.
- D5. `custom(angle:)` takes degrees, clockwise from the positive x axis. A second overload takes a
  SwiftUI `Angle` (see the known gaps).

## Options

`SymbolEffectOptions` is `Hashable` and `Sendable`.

- D6. `default` is the default set of options.
- D7. `repeating` prefers to repeat indefinitely and `nonRepeating` not to repeat. `repeat(_:)` with an
  `Int?` gives a preferred count, nil asking for the default number; large and small values may be clamped.
- D8. `speed(_:)` gives a preferred speed multiplier, 1.0 by default, which may be clamped.
- D9. Each of the five exists as a static member (starting from the default set) and as an instance
  member (a new set from the receiver).
- D10. From iOS 18, `repeat(_:)` also takes a `RepeatBehavior`: `continuous` (indefinite, continuous
  animation where there is one), `periodic` (indefinite, at regular intervals) and
  `periodic(_:delay:)`, both arguments optional: nil count is indefinite, nil delay the default delay.

## What UIImageView takes

`docs/spec/UIKit/UIImageView.md` names the probes; the declarations are entries of `api-docs/UIKit.json`.

- D11. `addSymbolEffect` and `removeSymbolEffect(ofType:)` take an effect with options, `animated` and a
  `UISymbolEffectCompletion`; three overloads differ in the constraint (discrete, indefinite, both).
  `setSymbolImage(_:contentTransition:options:completion:)` takes a content transition.
  `removeAllSymbolEffects(options:animated:)` takes no effect.
- D12. The completion receives a `UISymbolEffectCompletionContext` with `effect` (`any SymbolEffect`,
  maybe not the instance passed), `isFinished` and a weak `sender`. The page of `effect` says it is nil
  after a content transition, though its declared type is not optional.

In Nashi every one of these methods traps with its name: nothing animates.

## Unspecified: confirm with a probe

Equality (`==`) is the only public way to tell values apart. Each line gives the comparisons that
separate the answers.

- U1. Default value against an explicit choice: `.bounce == .bounce.up`, `== .bounce.down`,
  `== .bounce.byLayer`, `== .bounce.wholeSymbol`; the same for each modifier of each type.
- U2. Repetition and override: `.bounce.up.up == .bounce.up`; `.bounce.up.down == .bounce.down`;
  `.bounce.byLayer.wholeSymbol == .bounce.wholeSymbol`.
- U3. Independent modifiers: `.bounce.up.byLayer == .bounce.byLayer.up`, and against `.bounce.up` alone.
- U4. `.variableColor.iterative.cumulative == .variableColor.cumulative` and the reverse (D4), and
  whether `reversing` and the inactive-layer choice survive it.
- U5. Whether equal effects have equal `hashValue`s in one process (`Hashable` asks it; record it).
- U6. `configuration`: equal for equal effects; whether it differs between `.bounce` and `.bounce.up`,
  and between types (`.bounce.configuration == .pulse.configuration`, `.up` of bounce and of scale).
- U7. `replace`: `.replace == .replace.downUp`; the static `ReplaceSymbolEffect.downUp` against
  `.replace.downUp`; `.replace.magic(fallback: .replace.upUp)` against the same with `.replace.offUp`.
- U8. Options: `default` against `nonRepeating`, `repeating`, `speed(1)`, `repeat(nil)`; `repeating`
  against `repeat(nil)`; `nonRepeating` against `repeat(1)` and `repeat(0)`; each static member against
  the instance member on `default`.
- U9. Clamping: `repeat(0)` against `repeat(1)` and `repeat(-1)`; `repeat(1_000_000)` against
  `repeat(Int.max)`; `speed(0)` against `speed(-1)`; `speed(1e9)` against `speed(1e300)`.
- U10. Chaining: `speed(2).speed(3)` against `speed(3)` and `speed(6)`; `repeating.nonRepeating`
  against `nonRepeating`; `speed(2).repeat(3)` against `repeat(3).speed(2)`.
- U11. Behaviors: `repeat(.periodic)` against `repeating`, `repeat(.continuous)` and
  `repeat(.periodic(nil, delay: nil))`; `repeat(.periodic(3))` against `repeat(3)`.
  `RepeatBehavior` documents no conformance, so it is compared through the options.
- U12. `custom(angle:)`: 0 against `right`, 90 against `down`, 0 against 360.
- U13. Whether `import UIKit` alone makes the `Symbols` names visible. The existing probes import both.

## Not specified

- What any effect draws, how it moves, and when a completion is called.
- `String(describing:)` and reflection of the values.

## Probes

`conformance/probes/Symbols/SymbolEffects/` holds one compile probe per type or protocol that
`api-docs/Symbols.json` names and seventeen probes of values and equality (U1 to U13 and the classes
of D2). The holdout set repeats a part of them with other inputs: modifier override and order,
variable color combinations, configurations, repeat counts, speeds, repeat behaviors, replace and
magic replace, and custom angles. It does not repeat the compile probes, the classes, the hashes, the
static and instance options or U13.

`names_visible_through_uikit` imports `UIKit` without `Symbols` (U13). It builds on the simulator
(its golden), so `import UIKit` makes the names visible there; the target has to do the same.
