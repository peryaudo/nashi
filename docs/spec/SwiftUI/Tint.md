# SwiftUI tint

What `View.tint(_:)` colors on the target, and what is not established.

## Sources

- [View.tint(_:)](https://developer.apple.com/documentation/swiftui/view/tint(_:)): the color applies to the view and its contents
  in place of the accent color. How it shows depends on the control, its style, the platform and the context; on platforms other
  than macOS, bordered buttons color their labels with it.
- [CircularProgressViewStyle.init(tint:)](https://developer.apple.com/documentation/swiftui/circularprogressviewstyle/init(tint:)):
  deprecated in favor of `tint(_:)` ([Controls](Controls.md)).
- Oracle: `Shapes/pixels_tinted_foreground` (an unfilled shape in a button's label takes the tint, one outside of a button does
  not) and `SystemFont/return_mark_ink_tinted` (a navigation stack's back mark stays neutral in the light style, and its image view
  reports the tint).

## Target

A dynamic color is resolved by the color scheme of the environment, and `Color.red` is the system's red, as for a foreground
style. With a tint set the target paints in it:

- the unfilled shapes and the text of an enabled button's label; a text with a foreground style of its own, or under one, keeps it;
- the same parts of a navigation link's label outside a `List`; a linked row and its mark keep their colors;
- the track of a `Toggle` that is on, the filled part of a `Slider`, the spokes of a circular `ProgressView`;
- the insertion point of a focused `searchable` field.

The tint is also the `tintColor` of a hosted `Slider`, segmented control and navigation stack. A segmented `Picker` paints nothing
differently: UIKit colors its selected segment by a property of its own,
[selectedSegmentTintColor](https://developer.apple.com/documentation/uikit/uisegmentedcontrol/selectedsegmenttintcolor).

## Not probed

Only the two observations above are recorded. The following are the target's choices; a sample of the named point under a tint of
a color made from components, in both color schemes, would settle each.

- The text of a button's label, inside and outside a `List` and in a toolbar item, with and without a tint. Without a tint the
  target draws it in the foreground color.
- The label of a navigation link outside and inside a `List`, text and unfilled shape.
- The track of a `Toggle`, on from the start and after a tap; the filled part of a `Slider`; a spoke of a `ProgressView`.
- The selected segment and a title of a segmented `Picker`.
- The insertion point of a focused search field.
- `ShapeStyle.secondary` and further levels over a color foreground style. The target still stops with a diagnostic there: no
  source gives the values.
