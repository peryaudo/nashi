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

## Hierarchical levels

`ShapeStyle` has the static members
[secondary](https://developer.apple.com/documentation/swiftui/shapestyle/secondary-swift.type.property),
[tertiary](https://developer.apple.com/documentation/swiftui/shapestyle/tertiary-swift.type.property),
[quaternary](https://developer.apple.com/documentation/swiftui/shapestyle/quaternary-swift.type.property) and, from iOS 16,
[quinary](https://developer.apple.com/documentation/swiftui/shapestyle/quinary-swift.type.property), each a
`HierarchicalShapeStyle`.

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

## Probes without a golden yet

The items below are Unspecified by the documentation. A probe records each, with colors made from components; until the oracle
answers, the target's behavior above is its own choice. These probes have no holdout counterpart: the item's bound counts public
probes only.

| Question | Probe |
|---|---|
| Secondary style over a color, shape and text | `Tint/secondary_over_color`, `SystemFont/secondary_text_over_color` |
| Further levels over a color and over the default style | `Tint/levels_over_color`, `Tint/levels_default_foreground`, `Tint/compile_hierarchical_levels` |
| Toggle track, slider parts, progress spokes | `Tint/toggle_track_tinted`, `Tint/slider_parts_tinted`, `Tint/progress_spokes_tinted` |
| Segmented picker | `SystemFont/segmented_picker_tinted` |
| Button title: plain, disabled, own style, list row, toolbar | `SystemFont/button_label_ink`, `button_list_label_ink`, `button_toolbar_label_ink` |
| Navigation link outside and inside a list | `SystemFont/link_label_outside_list`, `link_label_in_list` |
| Navigation title, back mark, toolbar item | `SystemFont/navigation_title_tinted`, `pushed_screen_tinted` |
| Insertion point and magnifier of a search field | `SystemFont/search_field_tint_outside`, `search_field_tint_around_searchable`, `search_field_tint_on_content` |
