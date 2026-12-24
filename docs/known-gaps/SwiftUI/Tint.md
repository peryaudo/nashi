# Known gaps: SwiftUI tint

The colors are in [the memo](../../spec/SwiftUI/Tint.md); what it lists under "Not probed" is not verified against the oracle.

- `ShapeStyle.secondary` over a color foreground style stops with a diagnostic naming it, until the values are recorded.
  `ShapeStyle.tertiary`, `quaternary` and `quinary` have no `api-docs` entry and are not declared.
- `CircularProgressViewStyle.init(tint:)` stops with a diagnostic.
- The switch of a `Toggle` that was turned on after it first showed is painted only with a tint; without one its track stays gray.
- Not reached by a tint on the target: a `UIViewRepresentable`'s view, `TextField`, and the content of views the target does not
  have. `View.accentColor(_:)` is not declared.
