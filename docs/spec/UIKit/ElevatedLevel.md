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

So this area adds no probe for the color components.

## Unspecified

Each item names the public probes whose records tell the answers apart. Raw values of the level: unspecified -1, base 0, elevated 1.

| Item | Question | Probes |
|---|---|---|
| U1 | Which styles give the presented controller, its view and subviews the elevated level, and whether presenter and window keep theirs | `page_sheet_levels`, `form_sheet_levels`, `automatic_style_levels`, `full_screen_levels`, `over_full_screen_levels`, `current_context_levels`, `over_current_context_levels` |
| U2 | Whether `viewDidLoad`, `viewWillAppear`, `layoutSubviews` and `draw(_:)` see the same level in the receiver's traits and in `UITraitCollection.current` | the same probes, record `...Callbacks` |
| U3 | The levels in a chain of two presentations, and after the top one is dismissed | `sheet_over_sheet_levels`, `full_screen_over_sheet_levels`, `sheet_over_full_screen_levels` |
| U4 | The level of a child and of a view added after the sheet appeared, at once and after layout | `child_and_late_view_in_sheet` |
| U5 | How far a level written with `traitOverrides` reaches, into a presentation too | `override_base_on_presented`, `override_elevated_on_window`, `override_elevated_on_root` |
| U6 | What a presented view draws with a system background, a grouped one, or none set, and what the dimmed presenter shows just above a sheet | `drawn_page_sheet_*`, `drawn_full_screen_*`, `drawn_stacked_sheets_*` |
| U7 | The same for SwiftUI sheets and covers, alone and over a sheet | `swiftui_sheet_*`, `swiftui_cover_*`, `swiftui_sheet_over_sheet_*`, `swiftui_cover_over_sheet_*` |

## How to observe

- Presentations are made with `animated: false` in a window of the screen's size whose `overrideUserInterfaceStyle` sets the style.
- The probes of U1 and U2 set `UITraitCollection.current` to an empty collection first and restore it. A callback in which UIKit sets no current collection then reads unspecified.
- Callback records keep a value only where it differs from the one before, so the number of layout and drawing calls is not compared.
- SwiftUI content has no environment value for the level. The variant `marked` fills the presenting and the presented content with a dynamic color that is red at the elevated level, blue at the base
  level and green otherwise, and samples it.
- Drawn samples come from `drawHierarchy(in:afterScreenUpdates:)` at one pixel per point, away from the edges of the presented view.

## Not covered

Popovers, alerts, interactive dismissal, landscape and iPad, and the high-contrast style in a presentation have no probe in this area.
