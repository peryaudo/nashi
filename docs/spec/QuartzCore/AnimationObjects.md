<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/AnimationObjects

Spec memo for the animation objects of Core Animation as values: what a new object holds, setting and
reading, key-value access, default values and copies. Statements under "Documented behavior" are own-words
summaries of the cited pages; "Observed" states what the public probes of the area record.

## Sources

Read 2026-12-23, one page at a time. `Q` stands for `https://developer.apple.com/documentation/quartzcore`,
`G` for `https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreAnimation_guide`.
Each member has its page under its type's page; `api-docs/QuartzCore.json` gives the URL of each.

| Tag | Page |
|---|---|
| [MT] | Q/camediatiming and its eight property pages, Q/camediatimingfillmode, Q/fill-modes |
| [A] | Q/caanimation and its member pages |
| [D] | Q/caanimation/defaultvalue(forkey:) |
| [Del] | Q/caanimationdelegate and its two method pages |
| [Act] | Q/caaction, Q/caaction/run(forkey:object:arguments:) |
| [P] | Q/capropertyanimation and its member pages |
| [B] | Q/cabasicanimation and its member pages |
| [K] | Q/cakeyframeanimation and its member pages, Q/value-calculation-modes, Q/rotation-mode-values |
| [S] | Q/caspringanimation and its member pages |
| [Gr] | Q/caanimationgroup, Q/caanimationgroup/animations |
| [T] | Q/catransition and its member pages, Q/common-transition-types, Q/common-transition-subtypes |
| [VF] | Q/cavaluefunction, Q/cavaluefunctionname and the three value function collections |
| [FR] | Q/caframeraterange and its member pages |
| [KVC] | G/Key-ValueCodingExtensions/Key-ValueCodingExtensions.html |
| [W] | https://developer.apple.com/videos/play/wwdc2023/10158/ ("Animate with springs") |

## Scope

- The protocols `CAMediaTiming`, `CAAction`, `CAAnimationDelegate`.
- `CAAnimation`, `CAPropertyAnimation`, `CABasicAnimation`, `CAKeyframeAnimation`, `CASpringAnimation`,
  `CAAnimationGroup`, `CATransition`.
- The types their members name: `CAMediaTimingFillMode`, `CAValueFunction`, `CAValueFunctionName`,
  `CAAnimationCalculationMode`, `CAAnimationRotationMode`, `CATransitionType`, `CATransitionSubtype`,
  `CAFrameRateRange`. `CAMediaTimingFunction` is that of [CATransaction](CATransaction.md).
- Declarations: `Sources/QuartzCore/CAAnimation.swift`. No layer is given an animation. Gaps are in
  `docs/known-gaps/QuartzCore/AnimationObjects.md`.

## Documented behavior

Class tree
- `CAAnimation` is an `NSObject` that conforms to `CAAction`, `CAMediaTiming`, `NSCopying` and
  `NSSecureCoding`; apps create its concrete subclasses, not it [A]. `CAPropertyAnimation` is likewise
  abstract in intent; `CABasicAnimation` and `CAKeyframeAnimation` derive from it [P], `CASpringAnimation`
  from `CABasicAnimation` [S], `CAAnimationGroup` and `CATransition` from `CAAnimation` [Gr] [T].
- The pages of the subclasses list `Sendable`; that of `CAAnimation` does not [A] [P]. The oracle build
  rejects it: the `Sendable` conformance of `CAAnimation` is explicitly unavailable in iOS, and the
  subclasses inherit that, so none of them satisfies a `Sendable` requirement (request
  001798050696565-c824906b). `api-docs/QuartzCore.json` therefore lists no `Sendable` conformance for them.

Timing [MT]

| Property | Type | Documented default |
|---|---|---|
| `beginTime`, `timeOffset`, `duration`, `repeatDuration` | `CFTimeInterval` | 0 |
| `repeatCount` | `Float` | 0 |
| `speed` | `Float` | 1 |
| `autoreverses` | `Bool` | false |
| `fillMode` | `CAMediaTimingFillMode` | `removed` |

- A repeat count or repeat duration of 0 is ignored; with both given the behavior is undefined; a repeat
  count of `greatestFiniteMagnitude` repeats forever [MT].

Animation
- `timingFunction` is nil by default, meaning linear pacing; `isRemovedOnCompletion` is true; `delegate` is
  nil and, unusually, retained by the animation [A].
- `shouldArchiveValue(forKey:)` returns true by default [A].
- `defaultValue(forKey:)` returns a class's default for a property, or nil when none is set; a nil answer
  stands for the zero value of the property's type (identity for the transform types). For a key that is no
  property the result is undefined [D]. A subclass may override it to give a key with no set value a default
  [KVC].
- `CAAnimation` is a key-value coding container: any key may be set and read back, and `CGPoint`, `CGSize`,
  `CGRect` and `CATransform3D` values travel as `NSValue` [KVC].

Delegate and action
- `CAAnimationDelegate` inherits `NSObjectProtocol`; both methods are optional [Del]. They are called for
  animations on a layer, which this area does not have.
- `CAAction` has one method, `run(forKey:object:arguments:)`, the last argument being optional [Act].

Property animations
- `init(keyPath:)` takes an optional string that `keyPath` then holds. `isAdditive` and `isCumulative` are
  false by default, `valueFunction` nil [P].
- `fromValue`, `byValue` and `toValue` are optional values of any type; at most two should be set [B].

Keyframe animation [K]
- `values`, `path`, `keyTimes`, `timingFunctions`, the three cubic arrays and `rotationMode` are optional.
  `calculationMode` is `linear` by default; `rotationMode` nil. `values` is unused when `path` is set.
  Key times that do not fit the mode are ignored when the animation runs.

Spring animation [S]
- Defaults: `mass` 1, `stiffness` 100, `damping` 10, `initialVelocity` 0.
- `settlingDuration` is read-only: the estimated time to rest for the present parameters, which need not be
  `duration`. All four parameters affect it. The page's example, `fromValue` 0, `toValue` 640, damping 5,
  gives about 2.85 s, and damping 15 a little over 1 s. The formula is not documented.
- From iOS 17: `allowsOverdamping`, `perceptualDuration`, `bounce` and
  `init(perceptualDuration:bounce:)`, whose pages give declarations only. The last three are read-only or
  an initializer.
- [W] converts a perceptual duration and bounce (meant for -1...1) to mass 1, stiffness (2π / duration)²
  and a damping with one expression for bounce ≥ 0, in `4π`, `bounce` and `duration`, and
  `4π / (duration + 4π · bounce)` for a negative bounce. The grouping of the printed expressions is not
  reliable: see U6.

Group and transition
- `animations` is an optional array of animations. Their own `delegate` and `isRemovedOnCompletion` are
  ignored while they run in a group [Gr].
- `type` is `fade` by default, `subtype` nil, `startProgress` 0, `endProgress` 1. The progresses are meant to
  be in 0...1 with end not below start; otherwise the behavior is undefined [T].

Other types
- Fill modes `removed`, `forwards`, `backwards`, `both`; calculation modes `linear`, `discrete`, `paced`,
  `cubic`, `cubicPaced`; rotation modes `rotateAuto`, `rotateAutoReverse`; transition types `fade`,
  `moveIn`, `push`, `reveal`; subtypes `fromRight`, `fromLeft`, `fromTop`, `fromBottom`; value functions
  `rotateX/Y/Z`, `scale`, `scaleX/Y/Z`, `translate`, `translateX/Y/Z` [MT] [K] [T] [VF].
- `CAValueFunction(name:)` is failable and `name` gives the name [VF].
- `CAFrameRateRange` has `minimum`, `maximum`, an optional `preferred`, `init()`,
  `init(minimum:maximum:preferred:)` with `preferred` nil by default, and `default`; it is `Equatable` [FR].

## Observed

Probe names are under `QuartzCore/AnimationObjects/`. The numbers are those of the questions first asked.

- U1, U18 (`defaults_*`): every class and initializer starts with the timing values above, no timing function or
  delegate, removal on, a frame rate range of 0, 0 and no preference; the property, basic, keyframe, group and
  transition members start nil, false, `linear`, `fade`, 0 and 1. A group's `animations` is nil. A spring has
  mass 1, stiffness 100, damping 10, velocity 0, `allowsOverdamping` false, `settlingDuration` 1.4727,
  `perceptualDuration` 0.628319, `bounce` 0.5 (`defaults_spring`).
- U2 (`constants_*`, `value_function_names`): each raw value is the constant's name, except the rotation modes,
  `auto` and `autoReverse`. A value built from the string equals the constant.
- U3 (`stored_*`, `spring_*`): timing values, progresses, key times and all three of from, by and to are stored as
  given. A new spring given mass 0 or -2, stiffness 0 or -50, or damping -3 still answers the default.
- U4, U5: see "Settling". `duration` does not change `settlingDuration`; `speed` 4 divides it by 4
  (`settling_beside_timing_and_values`). `damping` answers what was set whatever `allowsOverdamping` is.
- U6 (`perceptual_*`): mass 1, stiffness (2π / duration)², damping (1 - bounce) · 4π / duration for bounce ≥ 0 and
  4π / (duration · (1 + bounce)) below, `allowsOverdamping` true, and `duration` set to the settling duration.
  Bounce 1.5 leaves damping 10; bounce -1 and duration 0 give infinite damping and a settling duration of 0.
  `perceptualDuration` is 2π · √(mass / stiffness) and `bounce` is 1 - ζ up to ζ = 1 and 1/ζ - 1 above, both from
  the present parameters (ζ = damping / (2 · √(stiffness · mass))).
- U7, U8 (`kvc_*`): numbers come as `NSNumber`, the string-backed types as strings, structures as `NSValue`.
  `removedOnCompletion`, `additive`, `cumulative` answer with and without `is`. Writing by key sets the typed
  property; the string "2.5" sets a duration of 2.5, nil zeroes a duration, an unknown constant string is kept,
  and a write to `settlingDuration` does not change it.
- U9: an arbitrary key is nil until set, answers the same object, and is nil again after nil. A dotted key path
  reads into a stored dictionary.
- U10 (`default_values_*`): only `removedOnCompletion` (true; `isRemovedOnCompletion` answers nil), `speed` 1,
  `fillMode`, `calculationMode`, `type`, `endProgress` 1, and a spring's mass, stiffness, damping and
  `allowsOverdamping` have a default; every other key answers nil.
- U11 (`default_override_*`): a subclass's override supplies the typed getter and the value by key of a property
  with nothing set, but not the value of an arbitrary key.
- U12, U13 (`copy_*`): a copy has the original's class, its values and arbitrary keys, and shares the same objects;
  later changes do not cross. A subclass's stored property starts afresh. Equality and hash are by identity.
- U14 (`delegate_retention*`): the animation and its copy retain the delegate until it is replaced or they die.
- U15 (`should_archive_value`): false for a property never set and for a key never set, true for an arbitrary key
  that has a value. The simulator contradicts the documented default of true [A].
- U16 (`value_function_*`): one instance per name; nil for an unknown name.
- U17 (`frame_rate_range_*`): `init()` and `default` are 0, 0, nil; a preference of 0 reads nil and equals none.

## Settling

Fitted to `settling_by_*`, `set_spring_parameters`, `perceptual_*` and `defaults_spring`; no page states it.
With m, k, c the parameters, v the initial velocity, β = c / 2m, ω = √(k / m), ζ as above. The spring starts one
unit from rest.

- c = 0: the greatest finite `Float`. c infinite: 0.
- ζ < 1: ln(1000 · (1 + |β - v| / √(ω² - β²))) / β.
- ζ = 1, or ζ > 1 with `allowsOverdamping` false: the first tenth of a second at which
  |(1 + (ω - v) t) · e^(-ωt)| stays below 0.001.
- ζ > 1 with `allowsOverdamping` true and v = 0: the same search over e^(-βt) · (cosh wt - (β / w) sinh wt),
  w = √(β² - ω²). The sign of the second term is opposite to the released spring's equation of motion; the
  recordings follow this form.
- The answer is divided by `speed`.

"Stays": at ζ = 1.00005 the distance passes zero near 0.1 s and the answer is 0.9 s (`settling_by_damping`).

## Inputs added after review

- U3, U4: a mass, stiffness or damping refused after another value was held (`spring_mass_zero`,
  `spring_mass_negative`, `spring_stiffness_zero`, `spring_damping_negative`); infinite mass, stiffness and
  initial velocity (the first three of those); duration -1 and a NaN bounce (`perceptual_zero_duration`,
  `perceptual_bounce_beyond_one`).
- U4, U5: overdamped and near-critical damping with `allowsOverdamping` true and nonzero velocities
  (`settling_by_initial_velocity`); speeds 0.5, 0, -1, and 2 on a perceptual spring
  (`settling_beside_timing_and_values`); `bounce` of an overdamped spring with `allowsOverdamping` false
  (`perceptual_of_key_path_spring`).
- U8: nil after a value under `speed`, `fillMode` and `removedOnCompletion`, and false under
  `isRemovedOnCompletion` (`kvc_nil_for_scalar`).
- U15: a property set explicitly (`should_archive_value`).

## Ended the process

In oracle request 001798050696565-c824906b:

- Assigning `preferredFrameRateRange` on a new detached `CABasicAnimation` the value
  `CAFrameRateRange(minimum: 90, maximum: 10)` (`preferred` not given) raised
  `NSInvalidArgumentException` (invalid range) and ended the process. Precondition: the maximum of an
  assigned range is not below its minimum. Making the value alone does not raise
  (`frame_rate_range_inverted_value`); `frame_rate_range_equal_bounds_assigned` stops one step short, with
  equal bounds, and `frame_rate_range_preferred_zero` assigns ordered ones.

## Not probed

Nashi's choice, and the input that would settle it:

- A starting velocity on an overdamped spring that may overdamp: traps. Damping 25 and 100 with
  `allowsOverdamping` true and velocities ±5 and ±100.
- A search past 10 000 s, a `speed` of 0 or below, an infinite mass, stiffness or velocity: `settlingDuration`
  traps. A very weak critical spring; speeds 0 and -1; each infinity.
- Speeds other than 4 are taken to divide too: speed 0.5.
- Whether a zero crossing before the last swing counts at critical damping: damping 20 with velocity 20.
- A refused spring parameter keeps the value held: mass 2, then -1.
- `bounce` of an overdamped spring that may not overdamp follows the same formula: damping 40, default flag.
- A negative perceptual duration or a NaN bounce: traps.
- Setting nil by key removes the value, so a property with a default answers it: `speed`, `fillMode`.
- `isRemovedOnCompletion` written by key is an arbitrary key; only `removedOnCompletion` sets the property.
- `shouldArchiveValue` is true for a property that was set: `duration` after `duration = 2`.
- `run(forKey:object:arguments:)`: with a layer it would add the animation, which is outside the area; the
  input would be a detached layer and a key, then the layer's `animationKeys()`.
- The delegate's two calls, which need an animation on a layer in a shown window.
- Archive round trips: the input would be an animation with an arbitrary key, archived and read back.

## Probe coverage

At most eighty public probes, compile probes among them. `api-docs/QuartzCore.json` names these eighteen
under `QuartzCore/AnimationObjects/`: `compile_type_` followed by `CAMediaTiming`,
`CAMediaTimingFillMode`, `CAAction`, `CAAnimationDelegate`, `CAAnimation`, `CAValueFunctionName`,
`CAValueFunction`, `CAPropertyAnimation`, `CABasicAnimation`, `CAAnimationCalculationMode`,
`CAAnimationRotationMode`, `CAKeyframeAnimation`, `CASpringAnimation`, `CAAnimationGroup`,
`CATransitionType`, `CATransitionSubtype`, `CATransition`, `CAFrameRateRange`. Each covers the type's
entries and conformances.
