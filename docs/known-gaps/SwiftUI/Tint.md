# Known gaps: SwiftUI tint

The colors are in [the memo](../../spec/SwiftUI/Tint.md); what it lists under "Not probed" is not verified against the oracle.

- A titled screen that is on the path from the start, over an untitled root, gets a large title on the oracle (bar 106
  points); the target keeps it inline (54). This is a navigation layout rule beside the tint.
  `SystemFont/pushed_screen_tinted` titles its root, so no probe holds the rule; open, not verified against the oracle
  by the current probes.
- The instance properties `secondary`, `tertiary`, `quaternary` and `quinary` of a `ShapeStyle` (as in `Color.red.secondary`)
  are not transcribed, declared or probed; open, not verified against the oracle.
- A hierarchical style as `fill(_:)` or `stroke(_:)` stops with a diagnostic; `foregroundStyle(_:)` draws it.
- `CircularProgressViewStyle.init(tint:)` stops with a diagnostic.
- Not reached by a tint on the target: a `UIViewRepresentable`'s view, `TextField`, and the content of views the target does not
  have. `View.accentColor(_:)` is not declared.
- `Tint/toggle_track_turned_on` stays quarantined: its oracle runs did not agree on the track of a tinted switch turned on
  by a binding write, so no golden holds it and it is not asked again. The target paints it as a switch on from the start
  (tint track, white thumb), which is not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Navigation.swift`:439: A Button title inside a sheet presented by `.sheet` attached to a view in a navigation toolbar item, enabled or disabled: from the code, the target paints it as a toolbar title (foreground color or the bar's gray) instead of the accent or tint.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TextAndImages.swift`:41: A template or symbol `Image` in the label of a `Button`, a `NavigationLink` or a toolbar item, with or without `tint(_:)`: the target draws it without the tint or accent.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/FormControls.swift`:183: `Toggle(isOn:)` with an `EmptyView` label beside other views of one `List` or `Form` row (for example after a `Text` in an `HStack`) or in a section footer: whether the switch stands at the leading or trailing edge of the toggle's frame, and the toggle's height. The target puts it at the leading edge.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Lists.swift`:482: The icon of a `Label` or of `Toggle(_:systemImage:isOn:)` in a `List` (not a `Form`) under `tint(_:)` on the `List`, its `Section` or its row, and in a `Form` or `List` whose row has a tint different from the tint on the whole container.
