# SwiftUI tint

What `View.tint(_:)` colors on the target, and what is not established.

## Sources

- [View.tint(_:)](https://developer.apple.com/documentation/swiftui/view/tint(_:)): the color applies to the view and its contents
  in place of the accent color. How it shows depends on the control, its style, the platform and the context; on platforms other
  than macOS, bordered buttons color their labels with it.
- [CircularProgressViewStyle.init(tint:)](https://developer.apple.com/documentation/swiftui/circularprogressviewstyle/init(tint:)):
  deprecated in favor of `tint(_:)` ([Controls](Controls.md)).
- [ShapeStyle.tint](https://developer.apple.com/documentation/swiftui/shapestyle/tint) and
  [TintShapeStyle](https://developer.apple.com/documentation/swiftui/tintshapestyle): a style that shows the current tint, and the
  app's accent color where none is set.
- Oracle: the probes named under "Recorded".

## Hierarchical levels

`ShapeStyle` has the static members
[secondary](https://developer.apple.com/documentation/swiftui/shapestyle/secondary-swift.type.property),
[tertiary](https://developer.apple.com/documentation/swiftui/shapestyle/tertiary-swift.type.property),
[quaternary](https://developer.apple.com/documentation/swiftui/shapestyle/quaternary-swift.type.property) and, from iOS 16,
[quinary](https://developer.apple.com/documentation/swiftui/shapestyle/quinary-swift.type.property), each a
`HierarchicalShapeStyle`.

## Recorded

The documentation leaves these unspecified; each line is what the named probe records.

- An unfilled shape in a button's label takes the tint; a shape outside of a button does not (`Shapes/pixels_tinted_foreground`).
- A button's title is the accent blue (0, 136, 255) without a tint and the tint with one; a style of its own wins. Disabled, it is
  (197, 197, 199) over white in a plain view and (191, 191, 191) in a list row, tinted or not (`SystemFont/button_label_ink`,
  `button_list_label_ink`).
- In a toolbar a title is black without a tint and the tint with one; disabled it is (177, 177, 177) over white
  (`SystemFont/button_toolbar_label_ink`).
- A navigation link outside a list paints text and shape as a button does; in a list both stay black and the mark gray, tinted or
  not (`SystemFont/link_label_outside_list`, `link_label_in_list`).
- A tinted stack's bar reports the tint, its toolbar items are painted in it and its large title is not, in both styles
  (`SystemFont/navigation_title_tinted`, `pushed_screen_tinted`). The back mark stays neutral in the light style
  (`return_mark_ink_tinted`); in the dark style it is the neutral (243, 243, 243) under a tint (`pushed_screen_tinted`), where an
  untinted one is (244, 243, 244) ([NavigationStack](NavigationStack.md)).
- A tint around a `NavigationStack` colors the search field and its insertion point. A tint on the searchable content, around the
  modifier or inside it, does not. The magnifier stays black (`SystemFont/search_field_tint_outside`,
  `search_field_tint_around_searchable`, `search_field_tint_on_content`).
- A slider's filled part is the tint under a white thumb (`Tint/slider_parts_tinted`).
- A tint on a `TabView` colors the selected tab item, shifted in lightness; the other items stay dark
  ([TabView, "Under a tint"](TabView.md#under-a-tint)). `ShapeStyle.tint` paints the tint as written, and the system's blue
  (0, 136, 255) without one (`TabView/tint_content_inherits_light`, `tint_absent_tab_view`).
- A circular progress view reports the tint. Its strongest spoke is (211, 81, 146) over white and (159, 40, 99) over black for a
  tint of (204, 51, 128) (`Tint/progress_spokes_tinted`).
- A tint changes no pixel of a segmented picker: white selected segment, (238, 238, 239) track and black titles over white
  (`SystemFont/segmented_picker_tinted`).
- The track of a tinted `Toggle` that is on from the start is the tint, under a white thumb, in both styles. Off, the track
  of a tinted one is (197, 197, 199) over white and (70, 70, 73) over black. The switch reports no tint color; the view
  around it reports the tint, on or off (`Tint/toggle_track_at_rest`). An untinted off track is also (70, 70, 73) at the
  sampled point in the dark style (`Appearance/dark_toggle_slider_points`).
- Over a color foreground style the secondary level has half the color's opacity, the tertiary a quarter, and the quaternary and
  quinary 0.18 of it, in both styles, for shapes and text (`Tint/secondary_over_color`, `levels_over_color`,
  `SystemFont/secondary_text_over_color`).
- Over the default style the levels are the label colors; the fifth is (60, 60, 67) at about 22/255 in the light style and
  (235, 235, 245) at about 20/255 in the dark one (`Tint/levels_default_foreground`).

## Target

A dynamic color is resolved by the color scheme of the environment, and `Color.red` is the system's red, as for a foreground
style. The target follows the recorded answers; the spoke's opacity is 0.855 of the tint in the light style and 0.78 in the dark.
The tint is also the `tintColor` of a hosted `Slider`, segmented control, progress view and navigation stack, and of the view
around a `Toggle`'s switch.

`ShapeStyle.tint` paints a shape, a text or a canvas in the tint of the environment that paints it. Without one it takes the
accent color, which on the target is the system's blue.

A switch that is turned on after it first showed, by a tap or by a write of its binding, is painted as one that is on
from the start: the track is the tint, and the system's green without one (by analogy with the switch that is on from the
start). Its views are those [FormControls](FormControls.md) records, so the track is painted in a layer.
Turned off again, it is painted as an off one.
The untinted colors after writes of the binding are recorded by the four probes below. In a row of a `Form`, a switch with
an empty label stands at the row's leading edge and the row holds it as content 28 points high, so the row is 58 high
(`Tint/toggle_track_written_form_light`, `toggle_track_written_form_dark`).

## Asked of the untinted switch

`Tint/toggle_track_written_light`, `toggle_track_written_dark`, `toggle_track_written_form_light` and
`toggle_track_written_form_dark` show an untinted switch off, write its binding on, off and on again, and after each write wait
one second and read once: the switch's frame and the track at 0.15, 0.32, 0.68 and 0.85 of its width, at mid height, in the
style and, for the last two, in a `Form` their names state. The wait is longer than a probe's usual second (R19) on purpose:
readings close together can fall into the switch's change. Their goldens hold the answers; a track turned on by a tap has no
oracle probe.

## A row's icon

The documentation does not say whether a tint colors the icon of a row's `Label` or of `Toggle(_:systemImage:isOn:)`. Eight
probes record the color at the center of a `circle.fill` icon under `.tint(.pink)`, in the light style. The rule recorded in
a `Form`, the same for the label and the toggle: the icon takes the tint set on the `Form` as a whole, and the accent
blue (0, 136, 255) where the `Form` has none; a tint set inside the `Form` does not color it.

- On the row's view the icon is blue, as in the untinted sibling row (`Tint/toggle_icon_row_tint`, `label_icon_row_tint`).
- On a `Section` around the row it is blue (`toggle_icon_section_tint`, `label_icon_section_tint`).
- On the `Form` it is the tint (`toggle_icon_form_tint`, `label_icon_form_tint`).
- Outside a list it is black with the tint on the view (`toggle_icon_outside_list`, `label_icon_outside_list`); these
  record the tinted view only.

## Not probed

- `ShapeStyle.tint` in a disabled view and in a button's label: the target paints the environment's tint, else the system's
  blue. Samples of a shape and a text in each would settle it.
- A row's icon in a `List`: the target takes the `Form` rule for it. Samples of the icon in a `List`, with the tint on the
  row, its `Section` and the `List`, would settle it.
- A row's icon outside a list without a tint: the target draws it as the tinted one, black. A sample of it would settle it.
- A row's icon under a tint on a view around the list, such as a `NavigationStack`: the target takes it for the list's
  own, as the environment hands it on. A sample of the icon there would settle it.
- A row's icon under a tint in the dark style, in a section's footer, and a `Label` with an icon that is no symbol:
  samples of those icons.
- The width a `Toggle` with an empty label reports in a list row (the target keeps the row's width), one in a list header,
  and one with an empty label beside other views of a row: their frames would settle it.
- The track of a tinted `Toggle` turned on by a binding write: `Tint/toggle_track_turned_on` is quarantined, its oracle runs
  did not agree, and it is not asked again. The target paints it as a switch that is on from the start.
- A disabled title in a list row or a toolbar in the dark style: the target takes white at the light style's opacity. A dark
  sample of each would settle it.
- A shape in a disabled button, a toolbar item or a disabled link, and a disabled link's title: samples of those points.
- A shape with a foreground style of its own in a button's or link's label: the target paints the style, as a text does. A
  sample of an unfilled shape there, under `.foregroundStyle(c)` and `.secondary` over it, would settle it.
- A level inside another level over a color, and the quinary level in a list header (the target stops with a diagnostic).
