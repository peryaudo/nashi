<!-- SPDX-License-Identifier: Apache-2.0 -->
# Symbols/SymbolEffects

Spec memo for the values of the `Symbols` module that `UIImageView` takes: the effect types, the
protocols that class them, and the options. No effect is drawn here.

State of this memo (2026-12-26): declarations from the documentation; values and equality from the
goldens of `Symbols/SymbolEffects` ("Values").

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
  SwiftUI `Angle`; Nashi declares it in `SwiftUI`, where it traps (see the known gaps).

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

## Values

Answers of the oracle to what the documentation leaves open; each names its probe. Equality (`==`) is
the only public way to tell values apart.

- U1. A default is its own value, different from every explicit choice: `.bounce != .bounce.up`, `.down`,
  `.byLayer`, `.wholeSymbol`, and likewise for the choices of other types that these probes name (`bounce_default_against_choices`,
  `other_types_default_against_choices`, `replace_directions`, `variable_color_combinations`).
- U2. A later modifier of the same kind replaces the earlier: direction with direction on bounce, scale and
  replace, layer choice with layer choice on bounce and scale (`later_modifier_of_same_kind`,
  `replace_directions`). On `.drawOn` and `.drawOff`, `individually` replaces `byLayer`, and `reversed` is
  kept beside `individually` in either order (`later_modifier_of_same_kind`).
- U3. Modifiers of different kinds are both kept, in either order, as recorded for bounce, scale and
  replace (`independent_modifiers_order`, `replace_directions`).
- U4. Variable color has three kinds (`cumulative`/`iterative`, `reversing`/`nonReversing`,
  `hideInactiveLayers`/`dimInactiveLayers`): each is replaced within itself and the others survive
  (`variable_color_combinations`).
- U5. Equal effects, options and configurations have equal hashes (`equal_effects_hash_alike`).
- U6. Configurations are equal for equal effects and differ when the types or the choices differ, between
  `.bounce` and `.bounce.up` too (`configurations_compared`).
- U7. The static `ReplaceSymbolEffect.downUp`, `offUp` and `upUp` each equal the corresponding
  instance modifier on `.replace`, and each differs from bare `.replace`. `magic(fallback:)`
  is told apart by the fallback alone: the receiver's direction and layer choice do not count, and it
  differs from `.replace` in its configuration (`replace_directions`, `magic_replace_fallbacks`).
- U8. `default` equals `speed(1)` and `repeat(nil)`, not `repeating` or `nonRepeating`. Each static member
  equals the instance member on `default` (`options_static_and_instance`).
- U9. No clamping shows: `repeat` with 0, 1, -1, `Int.min`, `Int.max` and large counts are all different,
  and so are `speed` with 0, negative, tiny, huge and infinite values; `speed(.nan)` does not equal itself
  (`options_repeat_counts`, `options_speed_values`).
- U10. A later speed replaces the earlier and a later repetition the earlier one; speed and repetition are
  both kept (`options_chaining`).
- U11. `repeating` is `repeat(.periodic)`, `nonRepeating` is `repeat(1)`, and `repeat(n)` is
  `repeat(.periodic(n))`. `continuous` differs from `periodic`. A nil delay differs from 0, and a negative
  delay from 0. A delay without a count is kept: it differs from `periodic` and `repeating`
  (`options_repeat_behaviors`, `options_repeat_counts`).
- U12. In `custom(angle:)`, `right` is 0, `down` 90, `left` 180 and `up` -90. Angles are not reduced by
  turns: 360 differs from 0, 390 from 30, 315 from -45, 450 from `down` and 630 from `up`. NaN does not
  equal itself. `forward` differs from `right`, `backward` from `left` and `clockwise` from
  `counterClockwise` (`wiggle_custom_angles`).
- U13. `import UIKit` alone makes the `Symbols` names visible (`names_visible_through_uikit`).

Nashi holds an effect as the choice made of each kind, and compares counts, speeds, delays and angles as
the numbers given.

## Not probed

The goal's forty public probes are used up and the set is closed. The public probes leave these out;
Nashi takes the rule of the recorded types for them, which is not verified against the oracle.

- A later modifier replacing one of the same kind: the layer choice of pulse, breathe, rotate, appear,
  disappear, wiggle and replace; the direction of rotate, appear and disappear; `plain` and `pulse` of
  breathe; one named direction of wiggle after another. On `DrawOn` and `DrawOff`, `wholeSymbol` against
  `individually`, and `reversed` against `nonReversed`.
- Modifiers of different kinds both kept: rotate, appear, disappear and breathe; a named direction of
  wiggle with a layer choice; `reversed` of `DrawOff` with `byLayer` or `wholeSymbol`.
- Two explicit choices differing: `clockwise` and `counterClockwise` of rotate; `up` and `down` of scale,
  appear and disappear; `cumulative` and `iterative`, `reversing` and `nonReversing`, hidden and dimmed
  inactive layers of variable color; `forward` against `backward` or `clockwise` of wiggle.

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
