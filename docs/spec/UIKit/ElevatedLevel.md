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
| U8 | In landscape a sheet is elevated too, after a turn and when presented there, and draws the elevated background over the whole screen | `sheet_in_landscape` |
| U9 | A level written on a presented controller after it is presented is read by the controller at once and by its view only after the next update. A view's own written level does not reach its controller | `override_after_presentation`, `override_on_view_in_presented` |
| U10 | From a presented sheet, `currentContext` and `overCurrentContext` present an elevated controller in the sheet's frame; `currentContext` takes the sheet's view out of the window, whether or not it defines a context | `context_presentations_over_sheet` |
| U11 | A sheet presented by a presented controller, over a sheet or over a full-screen cover, starts 10 points lower than one from the root | `sheet_over_sheet_levels`, `third_sheet_and_sheet_over_cover` |
| U12 | A sheet in another style than its window draws its background in its own style, and dims as the window's style does; a style changed under a sheet is followed at once | `sheet_in_other_style`, `style_changed_under_sheet` |
| U13 | A controller dismissed from a sheet and then presented full-screen, added as a child or made a root is at base. A view moved into a sheet reads elevated at once | `moved_and_reused_after_sheet` |
| U14 | Covers over covers stay at base. With three sheets all are elevated, and the two below the top one are drawn 370 points wide, 16 in from the sides, the lowest from 72 and the middle one from 62 | `cover_over_cover`, `third_sheet_and_sheet_over_cover` |
| U15 | In a sheet, a view's background color and a `draw(_:)` fill resolve at the elevated level. A layer's `cgColor` taken in `viewDidLoad` is that of `UITraitCollection.current` as the caller set it, so light in a dark window here | `drawn_colors_in_sheet` |
| U16 | From the root, `currentContext` takes the presenter's view out of the window, with its disappearance callbacks and, on dismissal, its appearance ones; `overCurrentContext` leaves it in, with none | `context_presentations_over_sheet` |

## Dimming

Above a page sheet the presenter is dimmed by 0.2 of black in the light style and 0.48 in the dark one (`drawn_page_sheet_*`). A sheet over a sheet starts 10 points lower, at 72, and dims the lower one by 0.12 in the light
style and by 0.286 in the dark one (`drawn_stacked_sheets_*`, `swiftui_sheet_over_sheet_*`).

## In the target

- The level is that of the nearest written override, presented controller's view or sheet at or above a view, else base; a view's own override goes before its controller's, and a written one before the presentation's.
- A controller's written level reaches its view at the view's next layout when the view is in a window, else at once (U9).
- `UITraitOverrides` declares the level alone.
- A controller that becomes a window's root or another's child drops the level of an earlier presentation (U13).
- A SwiftUI view that a UIKit full-screen presentation takes out of the window does not evaluate its state again until it is back; no probe asks what such a view evaluates on iOS. A SwiftUI full-screen cover is `overFullScreen` ([SwiftUI/EnvironmentActions](../SwiftUI/EnvironmentActions.md)) and leaves its presenter in the window.
- A child of the root that defines a context, or has such an ancestor below the root, traps when it asks for a current-context presentation.
- `currentContext` and `overCurrentContext` are presented from the window's root, where they cover as `fullScreen` and `overFullScreen` do, or from a presented controller, where they take the place of the sheet they are made in (U10). From a presented full-screen controller they fill the window; no probe asks that.

## How to observe

- Presentations are made with `animated: false` in a window of the screen's size whose `overrideUserInterfaceStyle` sets the style.
- The probes of U1 and U2 set `UITraitCollection.current` to an empty collection first and restore it. A callback in which UIKit sets no current collection then reads unspecified.
- Callback records keep a value only where it differs from the one before, so the number of layout and drawing calls is not compared.
- SwiftUI content has no environment value for the level. The variant `marked` fills the presenting and the presented content with a dynamic color that is red at the elevated level, blue at the base
  level and green otherwise, and samples it.
- Drawn samples come from `drawHierarchy(in:afterScreenUpdates:)` at one pixel per point, away from the edges of the presented view.

## Not covered

Popovers, alerts, interactive dismissal, iPad, and the high-contrast style in a presentation have no probe in this area.

## Inputs the rules cover

What the public probes vary, so that the combinations they leave out can be seen.

| Dimension | Asked by a public probe | Not asked |
|---|---|---|
| Style of the screen | light and dark set on the window; a style written on the presented controller, and the window's style changed while a sheet is up | a style written on a view |
| Presentation | the seven styles of U1, unanimated, from the window's root; context presentations from a sheet; sheets and covers over a sheet and over a cover; a third sheet | animated presentation, popovers |
| What is presented | a view controller with a subview, a child added after, a navigation and a tab bar controller, a hosting controller presented by UIKit, SwiftUI content of `.sheet(isPresented:)`, `.sheet(item:)`, `.fullScreenCover(isPresented:)`, representables, a medium detent | `fullScreenCover(item:)` |
| Where an override is written | window, root controller, presented controller before and after presentation, a view in the presented hierarchy, a controller and its view together | an override removed again |
| Color | the system backgrounds, grouped backgrounds, labels, fills and separators through a presented hierarchy, as a background color, a `draw(_:)` fill, a layer color, a SwiftUI color or style, an image tint, and the sheet's own default | a label's text |
| Orientation | portrait; a turn to landscape with a sheet up, a presentation in landscape, a turn back | iPad |

## Not probed

Each of these is Unspecified: confirm with a probe.

- The frame of the lower sheet with two sheets up. A recording of every sheet's frame, converted to the window, with two and with four page sheets up (unanimated, from the root) would settle the rule for the frames of U14, which the target does not apply: it leaves the lower sheets at their own frames.
- The dimming of a sheet over a full-screen cover: the target dims it as a first sheet. The golden of `third_sheet_and_sheet_over_cover` records colors there that no rule found explains.
- SwiftUI content of a sheet in landscape: its level and the colors of a `List` there. U8 records a UIKit page sheet only, and the target treats the SwiftUI sheet alike.
- A level read between `present` and its completion, and during an animated presentation and dismissal.
- A current-context presentation from a presented full-screen controller.
- A view's own written level, read before the next update.
- The level and colors of SwiftUI content of a sheet in landscape: the target gives the elevated ones, as U8 records for a UIKit sheet.
