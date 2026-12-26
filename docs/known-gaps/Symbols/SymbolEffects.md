<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: Symbols/SymbolEffects

- `WiggleSymbolEffect.custom(angle:)` with a SwiftUI `Angle`
  (https://developer.apple.com/documentation/symbols/wigglesymboleffect/custom(angle:)-1f09q) is in the
  inventory and not declared: `Angle` belongs to SwiftUI, which is built after `Symbols`. Its page has no
  abstract. The declaration has to come from `SwiftUI`.
- Effects are not drawn or played: every `UIImageView` symbol effect method traps
  (`docs/spec/Symbols/SymbolEffects.md`). `UISymbolEffectCompletionContext` is declared and never made.
- The `UIBarButtonItem` symbol effect methods are in `api-docs/UIKit.json` and belong to that area.
- SwiftUI's view modifiers that take these values are not part of this area.
- The availability attributes of the documented versions are not declared.
- `UISymbolEffectCompletionContext.sender` is documented as weak; the declaration has no `weak`, since
  nothing is stored.
- `compile_WiggleSymbolEffect_custom_angle_Angle` stays failing until the `Angle` overload is
  declared (first entry above).
- Open, not verified against the oracle: `.drawOn.individually.wholeSymbol == .drawOn.wholeSymbol`,
  `.drawOff.individually.wholeSymbol == .drawOff.wholeSymbol` and
  `.drawOff.reversed.nonReversed == .drawOff.nonReversed`. The goldens cover `byLayer` followed by
  `individually` and the two orders of `reversed` with `individually`, not these pairs. The goal's
  forty public probes are used up; a recording of the three comparisons would settle them.
