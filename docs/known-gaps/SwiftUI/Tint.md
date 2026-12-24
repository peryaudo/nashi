# Known gaps: SwiftUI tint

The colors are in [the memo](../../spec/SwiftUI/Tint.md); the probes it lists under "Probes without a golden yet" are not verified against the oracle.

- `ShapeStyle.secondary` over a color foreground style stops with a diagnostic naming it, until the values are recorded.
  The static members `ShapeStyle.tertiary`, `quaternary` and `quinary` are not declared: `Tint/compile_hierarchical_levels`,
  `Tint/levels_over_color` and `Tint/levels_default_foreground` wait for them.
- The instance properties `secondary`, `tertiary`, `quaternary` and `quinary` of a `ShapeStyle` (as in `Color.red.secondary`)
  are not transcribed, declared or probed; open, not verified against the oracle.
- `CircularProgressViewStyle.init(tint:)` stops with a diagnostic.
- The switch of a `Toggle` that was turned on after it first showed is painted only with a tint; without one its track stays gray.
- Not reached by a tint on the target: a `UIViewRepresentable`'s view, `TextField`, and the content of views the target does not
  have. `View.accentColor(_:)` is not declared.
