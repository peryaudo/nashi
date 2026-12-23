<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/AnimationObjects

Spec memo for the animation objects of Core Animation as values: what a new object holds, setting and
reading, key-value access, default values and copies. Statements under "Documented behavior" are own-words
summaries of the cited pages. The oracle has not run for this area.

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

## Unspecified: confirm with a probe

- U1. What a new object of each of the seven classes, `CAAnimation` and `CAPropertyAnimation` among them,
  answers for every property of its class and its superclasses. Record all, whether or not a default is
  documented above: a documented value may differ, a transition or group may differ in `duration`, and the
  optional arrays may be nil or empty. `preferredFrameRateRange`, `allowsOverdamping`,
  `perceptualDuration`, `bounce` and `settlingDuration` of a new spring have no documented value.
- U2. The raw value of every constant of the string-backed types above. The domain is finite: record it
  whole. Also: does a value built from that string equal the constant.
- U3. Whether values outside the documented ranges are stored as given, clamped or rejected: negative
  `duration`, `speed`, `repeatCount`; `repeatCount` and `repeatDuration` both set, read back; progresses
  -1 and 2, and end below start; unsorted `keyTimes`; three of `fromValue`, `byValue`, `toValue`; `mass`,
  `stiffness` 0 and negative, negative `damping`. A rejection may end the process: put each doubtful input
  in its own probe.
- U4. `settlingDuration` over damping below, at and above critical (`damping² = 4 · mass · stiffness`),
  several masses and stiffnesses, and initial velocities of both signs and 0, to full precision. Also
  whether `duration`, `fromValue`, `toValue`, `speed` or `allowsOverdamping` change it, with the page's
  example among the inputs.
- U5. Whether `allowsOverdamping` false changes what `damping` or `settlingDuration` answer for a damping
  above critical.
- U6. `init(perceptualDuration:bounce:)` with bounce -0.5, 0, 0.3, 1 and durations 0.3, 0.5, 2: `mass`,
  `stiffness`, `damping`, `duration`, `settlingDuration`, `allowsOverdamping`. For bounce ≥ 0 the candidate
  dampings (1 - bounce) · 4π / duration and 1 - 4π · bounce / duration differ; for bounce < 0 so do
  4π / (duration + 4π · bounce) and 4π / (duration · (1 + bounce)). Also what `perceptualDuration` and
  `bounce` answer on a spring made with `init(keyPath:)`, before and after setting the three parameters,
  and on either spring after a parameter is changed. Bounce ±1 and beyond, and duration 0, are edge inputs.
- U7. `value(forKey:)` of each property: the class of the box (`NSNumber`, `String`, the object, nil for
  `preferredFrameRateRange` or an `NSValue`), and which spellings answer: `removedOnCompletion` and
  `isRemovedOnCompletion`, `additive` and `isAdditive`, `cumulative` and `isCumulative`.
- U8. `setValue(_:forKey:)`: whether the typed property then answers the value; a number given as `String`;
  nil for a scalar key; a string under `fillMode`, `type` or `calculationMode` that names no constant; a
  read-only key (`settlingDuration`). Wrong types may end the process.
- U9. An arbitrary key: nil before it is set, the same object after, nil again after setting nil; and the
  same through `value(forKeyPath:)` with a dotted key over a stored dictionary or point.
- U10. `defaultValue(forKey:)` on each class for every property name of that class and its superclasses
  (a finite domain: record it whole) and for an unset key. A nil answer and a zero object are different.
- U11. An app subclass that overrides `defaultValue(forKey:)`: whether `value(forKey:)` of an arbitrary key
  and of `duration`, `speed`, a custom `removedOnCompletion`, and the typed getters, then answer the
  override; what setting the value, then nil, does.
- U12. `copy()`: whether the result has the class of the original (an app subclass too), which values and
  arbitrary keys it holds, whether `delegate`, `timingFunction`, `valueFunction`, the arrays and the
  animations of a group are the same instances, whether a later change of either side is seen by the other,
  and what becomes of a stored property of an app subclass.
- U13. `==` and `hash`: two new objects with equal values, and an object and its copy.
- U14. Whether the delegate is retained (a weak reference after the last other one goes), and released when
  the delegate is replaced or the animation freed; whether a copy retains it.
- U15. `shouldArchiveValue(forKey:)` for a property, an arbitrary key and a key at its default, on each class.
- U16. `CAValueFunction(name:)` for each name (record all), for an unknown raw value (nil or not), and
  whether two calls give one instance or equal ones.
- U17. `CAFrameRateRange()`, `.default` and a new animation's range: the three members, `preferred` nil or
  0, and `==` between them; `preferred` 0 passed in; minimum above maximum, which may end the process.
- U18. Whether `init(keyPath: nil)`, `init()` and `init(keyPath:)` of each subclass give the same defaults
  but for `keyPath`.

## Ended the process

In oracle request 001798050696565-c824906b:

- Assigning `preferredFrameRateRange` on a new detached `CABasicAnimation` the value
  `CAFrameRateRange(minimum: 90, maximum: 10)` (`preferred` not given) raised
  `NSInvalidArgumentException` (invalid range) and ended the process. Precondition: the maximum of an
  assigned range is not below its minimum. Making the value alone does not raise
  (`frame_rate_range_inverted_value`); `frame_rate_range_equal_bounds_assigned` stops one step short, with
  equal bounds, and `frame_rate_range_preferred_zero` assigns ordered ones.

## Not probed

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
