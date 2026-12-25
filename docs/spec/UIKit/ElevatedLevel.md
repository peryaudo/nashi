<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/ElevatedLevel

Spec memo for the interface level of what is presented over a screen, and the colors that follow it: `UITraitCollection.userInterfaceLevel` in presented view controllers and in SwiftUI sheets and
full-screen covers, on iPhone in portrait, in the light and the dark style.

## Sources

Fetched 2026-12-24, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/...`.

| Tag | Page |
|---|---|
| [level] | https://developer.apple.com/documentation/uikit/uitraitcollection/userinterfacelevel |
| [enum] | https://developer.apple.com/documentation/uikit/uiuserinterfacelevel |
| [dark] | https://developer.apple.com/design/human-interface-guidelines/dark-mode |

## Documented behavior

- D1. The level describes how high the content of a window stands visually [enum]. Window content usually has the base level, and parts that should stand out from what is under them get the elevated
  level. The system gives it to alerts and popovers, for example [level].
- D2. In the dark style the system has two sets of background colors, base and elevated, and the elevated ones are lighter, so that what is in front seems to come forward [dark].
- D3. With the system background colors, the change from base to elevated happens by itself when an interface comes to the foreground [dark].
- D4. No page read here says which presentation styles get the elevated level, what the presenter and the window keep, or what a level written with `traitOverrides` does to a later presentation.

## Recorded by an earlier item

The golden of `UIKit/UITraitCollection/resolved_system_colors_contrast_and_level` resolves every system color for both styles, both contrasts and both levels. At normal contrast:

- In the light style, base and elevated give the same components for all of them.
- In the dark style only the backgrounds differ. The labels, fills and separators do not.

| Color (dark) | Base | Elevated |
|---|---|---|
| `systemBackground`, `systemGroupedBackground`, `groupTableViewBackground` | 0, 0, 0 | 0.109804, 0.109804, 0.117647 |
| `secondarySystemBackground`, `secondarySystemGroupedBackground` | 0.109804, 0.109804, 0.117647 | 0.172549, 0.172549, 0.180392 |
| `tertiarySystemBackground`, `tertiarySystemGroupedBackground` | 0.172549, 0.172549, 0.180392 | 0.227451, 0.227451, 0.235294 |

The same golden gives the other colors the goal names. Each is the same at both levels in both styles (components as red, green, blue, alpha; grays with one value for all three are written once):

| Color | Light | Dark |
|---|---|---|
| `label` | 0, alpha 1 | 1, alpha 1 |
| `secondaryLabel` | 0.235294, 0.235294, 0.262745, 0.6 | 0.921569, 0.921569, 0.960784, 0.6 |
| `tertiaryLabel` | 0.235294, 0.235294, 0.262745, 0.298039 | 0.921569, 0.921569, 0.960784, 0.298039 |
| `quaternaryLabel` | 0.235294, 0.235294, 0.262745, 0.176471 | 0.921569, 0.921569, 0.960784, 0.156863 |
| `systemFill` | 0.470588, 0.470588, 0.501961, 0.2 | 0.470588, 0.470588, 0.501961, 0.36 |
| `secondarySystemFill` | 0.470588, 0.470588, 0.501961, 0.16 | 0.470588, 0.470588, 0.501961, 0.32 |
| `tertiarySystemFill` | 0.462745, 0.462745, 0.501961, 0.12 | 0.462745, 0.462745, 0.501961, 0.24 |
| `quaternarySystemFill` | 0.454902, 0.454902, 0.501961, 0.08 | 0.462745, 0.462745, 0.501961, 0.18 |
| `separator` | 0.235294, 0.235294, 0.262745, 0.12 | 0.329412, 0.329412, 0.345098, 0.5 |
| `opaqueSeparator` | 0.776471, 0.776471, 0.784314, 1 | 0.219608, 0.219608, 0.227451, 1 |

The backgrounds in the light style are 1 for `systemBackground`, `tertiarySystemBackground` and `secondarySystemGroupedBackground`, and 0.94902, 0.94902, 0.968627 for the other three.

That golden resolves a color against a trait collection the probe builds. It does not show which collection a presented hierarchy, a drawn view or SwiftUI content resolves with; the area's probes ask that.

## Oracle answers

Each answer names the public probes that show it. They answer the questions this memo first left open.

| Item | Answer | Probes |
|---|---|---|
| U1 | `pageSheet`, `formSheet`, `automatic`, `currentContext` and `overCurrentContext` give the presented controller, its view and subviews the elevated level; `fullScreen` and `overFullScreen` leave them at base. Presenter and window keep theirs. A dismissed controller and what is still below its view keep the level it had | `page_sheet_levels`, `form_sheet_levels`, `automatic_style_levels`, `full_screen_levels`, `over_full_screen_levels`, `current_context_levels`, `over_current_context_levels` |
| U2 | `viewDidLoad` and `viewWillAppear` read the presentation's level in the receiver's traits, while `UITraitCollection.current` still holds what the caller set; `layoutSubviews` and `draw(_:)` read it in both | the same probes, record `...Callbacks` |
| U3 | A sheet over a sheet is elevated, as is the lower one. A full-screen cover over a sheet is at base: the level is not inherited from the presenter. The presenter it takes out of the window keeps its level and its dark style | `sheet_over_sheet_levels`, `full_screen_over_sheet_levels`, `sheet_over_full_screen_levels` |
| U4 | A child and a view added later are elevated at once. A detached one reads base, as does a view moved to the presenter | `child_and_late_view_in_sheet` |
| U5 | `.base` written on a page-sheet controller before it is presented holds for it, its view and child, and does not reach what it presents next; `.elevated` on the window reaches every presentation; on the root it does not reach a full-screen presentation, and a later page sheet is elevated by itself | `override_base_on_presented`, `override_elevated_on_window`, `override_elevated_on_root` |
| U6 | A sheet with no background set draws `systemBackground` at the elevated level; a full-screen cover with none set draws nothing | `drawn_page_sheet_*`, `drawn_full_screen_*`, `drawn_stacked_sheets_*` |
| U7 | SwiftUI sheets are elevated and covers are not, alone and over a sheet, and the content resolves its colors so | `swiftui_sheet_*`, `swiftui_cover_*`, `swiftui_sheet_over_sheet_*`, `swiftui_cover_over_sheet_*` |

## Dimming

Above a page sheet the presenter is dimmed by 0.2 of black in the light style and 0.48 in the dark one (`drawn_page_sheet_*`). A sheet over a sheet starts 10 points lower, at 72, and dims the lower one by 0.12 in the light
style and by 0.286 in the dark one (`drawn_stacked_sheets_*`, `swiftui_sheet_over_sheet_*`).

## In the target

- The level is that of the nearest written override, presented controller's view or sheet at or above a view, else base; a view's own override goes before its controller's, and a written one before the presentation's.
- `UITraitOverrides` declares the level alone.
- In landscape a sheet fills the window as a full-screen cover does, and is at base: the documentation says a sheet becomes a full-screen cover in a vertically compact environment (https://developer.apple.com/documentation/swiftui/view/sheet(ispresented:ondismiss:content:)), and a cover is at base (U1). Listed under "Not probed".
- A controller that becomes a window's root or another's child drops the level of an earlier presentation; no probe asks what iOS does there.
- A SwiftUI view that a UIKit full-screen presentation takes out of the window does not evaluate its state again until it is back; no probe asks what such a view evaluates on iOS. A SwiftUI full-screen cover is `overFullScreen` ([SwiftUI/EnvironmentActions](../SwiftUI/EnvironmentActions.md)) and leaves its presenter in the window.
- A child of the root that defines a context, or has such an ancestor below the root, traps when it asks for a current-context presentation.
- `currentContext` and `overCurrentContext` are presented from the window's root alone, where the root is the context whatever `definesPresentationContext` holds: they then cover as `fullScreen` and `overFullScreen` do. From a presented controller they trap.

## How to observe

- Presentations are made with `animated: false` in a window of the screen's size whose `overrideUserInterfaceStyle` sets the style.
- The probes of U1 and U2 set `UITraitCollection.current` to an empty collection first and restore it. A callback in which UIKit sets no current collection then reads unspecified.
- Callback records keep a value only where it differs from the one before, so the number of layout and drawing calls is not compared.
- SwiftUI content has no environment value for the level. The variant `marked` fills the presenting and the presented content with a dynamic color that is red at the elevated level, blue at the base
  level and green otherwise, and samples it.
- Drawn samples come from `drawHierarchy(in:afterScreenUpdates:)` at one pixel per point, away from the edges of the presented view.

## Not covered

Popovers, alerts, interactive dismissal, landscape and iPad, and the high-contrast style in a presentation have no probe in this area.

## Inputs the rules cover

What the public probes vary, so that the combinations they leave out can be seen. The probes named in "Asked, not yet recorded" have no golden yet.

| Dimension | Asked by a public probe | Not asked |
|---|---|---|
| Style of the screen | light and dark set on the window; a style written on the presented controller, and the window's style changed while a sheet is up | a style written on a view |
| Presentation | the seven styles of U1, unanimated, from the window's root; context presentations from a sheet; sheets and covers over a sheet and over a cover; a third sheet | animated presentation, popovers |
| What is presented | a view controller with a subview, a child added after, a navigation and a tab bar controller, a hosting controller presented by UIKit, SwiftUI content of `.sheet(isPresented:)`, `.sheet(item:)`, `.fullScreenCover(isPresented:)`, representables, a medium detent | `fullScreenCover(item:)` |
| Where an override is written | window, root controller, presented controller before and after presentation, a view in the presented hierarchy, a controller and its view together | an override removed again |
| Color | the system backgrounds, grouped backgrounds, labels, fills and separators through a presented hierarchy, as a background color, a `draw(_:)` fill, a layer color, a SwiftUI color or style, an image tint, and the sheet's own default | a label's text |
| Orientation | portrait; a turn to landscape with a sheet up, a presentation in landscape, a turn back | iPad |

## Asked, not yet recorded

| Items below | Probes |
|---|---|
| P1, P2 | `sheet_in_other_style`, `style_changed_under_sheet` |
| P3 | `containers_in_sheet` |
| P4, P5, P14 | `hosting_controller_presented`, `representable_in_swiftui_presented` |
| P6, P7 | `system_colors_through_presented`, `drawn_colors_in_sheet`, `swiftui_styles_presented` |
| P8, P12 | `moved_and_reused_after_sheet` |
| P9, P10 | `override_on_view_in_presented`, `override_after_presentation` |
| P11 | `context_presentations_over_sheet`, `cover_over_cover` |
| P15 | `sheet_in_landscape` |
| P16, P17 | `third_sheet_and_sheet_over_cover` |

The presenter's view and appearance callbacks of a current-context presentation from the root are asked by `context_presentations_over_sheet`. P13 has no probe.

## Not probed

Each of these is Unspecified: confirm with a probe. No page read here answers them.

- P1. Sheet in another style than its window: a dark presented controller (`overrideUserInterfaceStyle`) over a light window, and the reverse. The dimming above it is that of the window's style or of the sheet's (0.8 against 0.52 of white in the first case), and the sheet's default background follows its own style or the window's.
- P2. Style of the window changed while a sheet is up: the sheet's default background, a background color set on it and the dimming change at once, or keep the earlier style.
- P3. A navigation controller or tab bar controller presented as a sheet: whether its view, its child, the bar and a view pushed later read elevated, and what the child reads in `viewDidLoad` and `viewWillAppear`, in its traits and in `UITraitCollection.current`; which background each draws.
- P4. A hosting controller presented by UIKit as a page sheet and as a full-screen: the marked color and the default background of its SwiftUI content, which are the same as for a SwiftUI sheet or are not.
- P5. A representable's view or controller inside a SwiftUI sheet and cover: the level it reads when made and when updated.
- P6. Which level a secondary, grouped, fill, label or separator color takes in a sheet when it is a view's `backgroundColor`, is set as fill in `draw(_:)`, or is used as `Color(uiColor:)` or a SwiftUI style (`.background`, `.fill.tertiary`, `.primary`): the elevated components or the base ones.
- P7. A layer color taken from a dynamic color in `viewDidLoad` of a sheet's controller (`cgColor`): the elevated components, the base ones, or those of the current collection then.
- P8. A view moved from the presenter into a sheet and back: the level it reads and draws with at once and after layout, and whether `registerForTraitChanges` for the level calls its handler.
- P9. `.base` or `.elevated` written on a view inside a sheet or a cover, and on a controller after it is presented: the level of the view, its subviews and the sheet's default background (the written one, or the presentation's).
- P10. `.elevated` on a full-screen presented controller with no background set: it draws nothing as in U6, or `systemBackground` at the elevated level.
- P11. `overFullScreen` over a sheet, and a cover over a cover: elevated as the lower one, or at base as U3.
- P12. A controller dismissed from a sheet and then presented full-screen, added as a child of the root, or made a window's root: base, or elevated still.
- P13. A level read between `present` and its completion, and during an animated presentation and dismissal: base, elevated or unspecified.
- P14. A sheet with `presentationDetents` of `.medium`: the level of its content and the color it draws.
- P15. The level of a sheet in landscape, and after a turn with a sheet up: a level read and a picture there would settle it.
- P16. A third sheet over two, and a sheet over a full-screen cover as drawn: the target places and dims a third sheet as the second, and a sheet over a cover as a first one. A recording of the picture of each would settle it.
- P17. What the lower sheet itself does while another lies over it (its frame and size): the probes sample one point of it above the upper sheet.
