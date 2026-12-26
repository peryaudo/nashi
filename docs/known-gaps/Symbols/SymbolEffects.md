<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: Symbols/SymbolEffects

- `WiggleSymbolEffect.custom(angle:)` with a SwiftUI `Angle`
  (https://developer.apple.com/documentation/symbols/wigglesymboleffect/custom(angle:)-1f09q) is declared
  in `SwiftUI` and traps: no golden records what value it gives. Not verified against the oracle, and not
  probed since the goal's forty public probes are used up. Comparing `custom(angle: Angle.degrees(30))` with
  `custom(angle: 30.0)`, `custom(angle: Angle.degrees(90))` with `down`, and
  `custom(angle: Angle.radians(.pi / 2))` with `custom(angle: 90.0)` would settle it.
- Effects are not drawn or played: every `UIImageView` symbol effect method traps
  (`docs/spec/Symbols/SymbolEffects.md`). `UISymbolEffectCompletionContext` is declared and never made.
- The `UIBarButtonItem` symbol effect methods are in `api-docs/UIKit.json` and belong to that area.
- SwiftUI's view modifiers that take these values are not part of this area.
- The availability attributes of the documented versions are not declared.
- `UISymbolEffectCompletionContext.sender` is documented as weak; the declaration has no `weak`, since
  nothing is stored.
- Open, not verified against the oracle: several comparisons of modifiers, listed under "Not probed" in
  `docs/spec/Symbols/SymbolEffects.md` (replacement, combination and difference of choices on types
  other than those recorded, among them `wholeSymbol` against `individually` and `reversed` against
  `nonReversed` of the draw effects). The goal's forty public probes are used up; recordings of those
  comparisons would settle them.
