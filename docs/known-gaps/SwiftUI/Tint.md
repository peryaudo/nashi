# Known gaps: SwiftUI tint

The colors are in [the memo](../../spec/SwiftUI/Tint.md); what it lists under "Not probed" is not verified against the oracle.

- `SystemFont/pushed_screen_tinted` fails: the oracle gives a titled screen that is on the path from the start, over an untitled
  root, a large title (bar 106 points). The target keeps it inline (54), so the probe's title region is empty. This is a navigation
  layout rule beside the tint.
- The instance properties `secondary`, `tertiary`, `quaternary` and `quinary` of a `ShapeStyle` (as in `Color.red.secondary`)
  are not transcribed, declared or probed; open, not verified against the oracle.
- A hierarchical style as `fill(_:)` or `stroke(_:)` stops with a diagnostic; `foregroundStyle(_:)` draws it.
- `CircularProgressViewStyle.init(tint:)` stops with a diagnostic.
- The switch of a `Toggle` that was turned on after it first showed is painted only with a tint; without one its track stays gray.
  In the light style the target draws no thumb for a `Toggle`.
- Not reached by a tint on the target: a `UIViewRepresentable`'s view, `TextField`, and the content of views the target does not
  have. `View.accentColor(_:)` is not declared.
- `SystemFont/secondary_text_over_color` fails on its samples over black: the lightest point of a cell's box is the window's white
  beside the black ground (the oracle records (255, 255, 255) there), which depends on where the text's width puts the box's edge.
- `SystemFont/button_toolbar_label_ink` draws four full windows and can pass the 10-second limit on a loaded machine.
