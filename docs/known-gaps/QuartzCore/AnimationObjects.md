<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/AnimationObjects: known gaps

- SceneKit members of `CAAnimation`: `init(SCNAnimation:)`, `usesSceneTimeBase`, `fadeInDuration`,
  `fadeOutDuration`, `animationEvents` and the conformance to `SCNAnimationProtocol`
  (https://developer.apple.com/documentation/quartzcore/caanimation). Nashi has no SceneKit, so they are
  not declared; `api-docs/QuartzCore.json` files them under `QuartzCore/SceneKitAnimation`.
- `CATransition.filter` is not listed for iOS
  (https://developer.apple.com/documentation/quartzcore/catransition/filter) and is not declared.
- The deprecated `kCA…` string constants behind the string-backed types are not declared.
- Running an animation on a layer is not part of the area: `run(forKey:object:arguments:)`, the delegate's
  calls, the effect of `isRemovedOnCompletion`, `fillMode`, repeats and every interpolation property.
  The values are stored and read only. `QuartzCore/LayerAnimations` takes up explicit animations.
- `CALayer` does not yet conform to `CAMediaTiming`; the area leaves `CALayer` unchanged.
- Archiving an animation or a value function (`init(coder:)`, `encode(with:)`).
- `CASpringAnimation.settlingDuration` and `init(perceptualDuration:bounce:)` trap for the inputs the memo
  names so under "Not probed".
- Review finding open, not verified against the oracle: `Sources/QuartzCore/CAAnimation.swift`:115: `value(forKey:)` for `type`, `calculationMode` or `endProgress` on a new animation whose class has no such property (for example `type` on `CABasicAnimation`): Nashi answers nil although `defaultValue(forKey:)` answers a value.
- Review finding open, not verified against the oracle: `Sources/QuartzCore/CASpringSettling.swift`:10: `CASpringAnimation.settlingDuration` and `init(perceptualDuration:bounce:)` for a heavily overdamped spring with `allowsOverdamping` true that rests later than 10 000 s (for example perceptualDuration 0.5, bounce -0.9999): Nashi traps.
