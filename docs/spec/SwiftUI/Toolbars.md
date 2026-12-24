<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Toolbars

Spec memo for `toolbar` with placements, `ToolbarItemGroup`, several items and `if` in the builder, `toolbar(_:for:)`, `toolbarBackground` and
`navigationBarTitleDisplayMode`. One `ToolbarItem` in the default placement, the bar, titles, the back button, the shape behind the bar's buttons
and its shadow are in [NavigationStack](NavigationStack.md), which this memo builds on. What is left out is in
[the gaps file](../../known-gaps/SwiftUI/Toolbars.md).

## Scope

What must match: frames of bar, items and content, the order of items, the public structure of the window, the accessibility tree, and what a tap
reaches (the last shown on the target alone). The bound is 60 public probes. How single pixels are drawn is bounded by PROMPT.md §7.6, "Single
pixels in a line of an app". A bar or group of buttons that floats over the content has a soft shadow where it has one on iOS, and no glass
(ADR-0301). A unit test on the picture of a session finds each drawn part, texts among them, at its place.

## Sources

Fetched 2026-12-24, one page a second, as JSON under `https://developer.apple.com/tutorials/data/documentation/swiftui/`. S stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [topics] | S/toolbars |
| [toolbar] [views] | S/view/toolbar(content:), S/view/toolbar(content:)-7vdkx |
| [TIP] | S/toolbaritemplacement |
| [P.name] | S/toolbaritemplacement/name in lower case, one page for each of `automatic` and the members of D5 to D12 |
| [G] [G.init] [G.label] | S/toolbaritemgroup, /init(placement:content:), /init(placement:content:label:) |
| [TCB] | S/toolbarcontentbuilder, the `ToolbarContent` overloads of `buildBlock` (suffixes -1fjnr, -7ansp, -59oav, -61jaj, -5vqsj, -6f1h8, -7t10z, -6pokm, -51l35) and buildif(_:)-8nv4q |
| [TC] | S/toolbarcontent |
| [vis] | S/view/toolbar(_:for:), S/visibility |
| [TP] | S/toolbarplacement, with /automatic, /navigationbar, /tabbar, /bottombar |
| [bg] [bgvis] | S/view/toolbarbackground(_:for:), S/view/toolbarbackground(_:for:)-7lv0f |
| [mode] [TDM] | S/view/navigationbartitledisplaymode(_:), S/navigationbaritem, S/navigationbaritem/titledisplaymode and its three cases |

The pages describe a later SDK than the pinned oracle (iOS 26.2). `toolbar(_:for:)`, `toolbarBackground(_:for:)` with a `Visibility` and the
`navigationBar…` placements are deprecated only from 27.3, so they are current here.

## Documented behavior

### Content

- D1. `toolbar(content:)` takes `ToolbarContent` [toolbar], or views [views]. The pages say items are given either each in a `ToolbarItem` or as a
  `ToolbarItemGroup`; nothing says where plain views go.
- D2. Each view of a `ToolbarItemGroup` gets an item of its own, in the group's placement [G.init]. The default placement is `automatic`.
- D3. The builder takes one to ten expressions and an `if` without `else` [TCB].
- D4. Items that do not fit may go to an overflow menu [TIP]. Outside this area.

### Placements on iOS

- D5. `automatic`: the trailing side of the navigation bar [P.automatic].
- D6. `principal`: the center of the navigation bar, and it takes precedence over the title of `navigationTitle` [P.principal].
- D7. `cancellationAction`: the leading edge of the bar [P.cancellationAction]. `confirmationAction`: the same place as `primaryAction`
  [P.confirmationAction], which is the trailing edge [P.primaryAction].
- D8. `destructiveAction`: the trailing edge [P.destructiveAction].
- D9. `navigation`: the leading edge; in a compact width with a system item such as the back button there, the place of `primaryAction`
  [P.navigation].
- D10. `topBarLeading` and `topBarTrailing`: the two edges of the navigation bar [P.topBarLeading] [P.topBarTrailing]. The deprecated
  `navigationBarLeading` and `navigationBarTrailing` name the same edges [P.navigationBarLeading] [P.navigationBarTrailing].
- D11. `bottomBar`: the bottom toolbar [P.bottomBar]. `status`: the center of the bottom toolbar, for information and not for actions [P.status].
- D12. `keyboard`: above the software keyboard when it is up, at the bottom of the screen with a hardware keyboard [P.keyboard].
  `secondaryAction`: a frequent but not required action; no place is given [P.secondaryAction].

### Visibility and background

- D13. `toolbar(_:for:)` states a preferred visibility for the bars named, several at once; it flows up to the nearest container that draws the
  bar, and may not be met [vis]. A `Visibility` is `automatic`, `visible` or `hidden` [vis].
- D14. The placements of bars are `automatic` (the navigation bar on iOS), `navigationBar`, `tabBar` and `bottomBar` [TP]. A call with no bar is
  `automatic` by the page's example of `.toolbar(.hidden)` [vis].
- D15. `toolbarBackground(_:for:)` states a preferred shape style for the background of the bars, flowing up like D13; inside a tab view it holds
  while the tab is active [bg].
- D16. With a `Visibility` it states whether the background shows. `automatic` makes it depend on where a list or scroll view rests; at the end of
  the content the bar's background is transparent; `visible` keeps it [bgvis].

### Title display mode

- D17. `navigationBarTitleDisplayMode(_:)` sets `automatic`, `inline` (in the bar's standard bounds) or `large` (a large title in an expanded
  bar); `automatic` takes over the mode of the item before [mode] [TDM].

## Recorded by earlier items

The goldens and measurements are cited in [NavigationStack](NavigationStack.md):

- The bar at (0, 62, 402, 54) inline and (0, 62, 402, 106) with a large title on a 402 by 874 screen.
- A text button alone: a shape 44 high at y 62 that ends 16 points from the bar's edge, the content at least 4 inside, one shadow and rim
  ([the shape](NavigationStack.md#the-shape-behind-a-text-button-in-the-bar)).
- Several shown items in the trailing place share one shape.
- A back button: a circle 44 by 44 at (16, 62).
- A sheet's bar is the same bar.

## Declarations

- In `Sources/SwiftUI/Toolbars.swift`, all trapping: the placements of D6 to D12, `ToolbarItemGroup.init(placement:content:)`, `buildBlock` for two
  to ten items, `buildIf`, `toolbar(content:)` with views, `toolbar(_:for:)`, both `toolbarBackground(_:for:)`, `ToolbarPlacement` with four
  members, and `navigationBarTitleDisplayMode(_:)`. `NavigationBarItem.TitleDisplayMode` is an enum with its three cases.
- `extension Optional: ToolbarContent where Wrapped: ToolbarContent` follows from the return type of `buildIf`; the protocol's page does not list
  it.
- `ToolbarItem.init(placement:content:)` drops the placement today, which was harmless with one placement; it must be kept.
- `Group` as toolbar content, and any content that is not one `ToolbarItem`, is read by the existing code as no item at all. The implementation
  must read every content form declared here, `Group` among them, and trap on what it does not read.

## How to observe

- Mount a `NavigationStack` in a hosting controller as the root of a visible window of the screen's size, as the NavigationStack probes do.
  Disable animations and wait for rest before every record.
- Item content: a `Color` of fixed size with a different width for each item, its `GeometryReader` writing the global frame under the item's name,
  and `accessibilityLabel`; the order along x is then exact and free of the system font. Text buttons only where the question is the button's own
  look; keep the system font's widths out of exact comparisons.
- Content below: a flexible `Color` with a `GeometryReader` for frame and `safeAreaInsets`.
- Bar: the window tree by public UIKit API (public class names only), bar and tab bar frames and `isHidden`, the controller's
  `isNavigationBarHidden`, and the session's accessibility tree with labels, traits and frames.
- Backgrounds: sample points of the offscreen drawing of the window with an opaque background style of a saturated color, inside the bar, beside an
  item and in the status area.
- A tap cannot be delivered on the oracle's host. What a tap reaches is shown on the target by a unit test through the session: tap each item's
  accessibility frame and record which action ran, and tap between items.

## Unspecified: confirm with a probe

### Order and places

- U1. Two items in one trailing placement: is the first declared left of the second? Record x of each, for two `ToolbarItem`s, for a group of
  three, and for two `toolbar` modifiers on the same and on nested views.
- U2. `primaryAction`, `confirmationAction`, `destructiveAction`, `automatic` and `topBarTrailing` together, declared in an order unlike that
  list: x of each tells order by declaration from order by placement, and whether they share one shape or several.
- U3. Whether `confirmationAction` differs from `primaryAction` in shape, fill or size (a filled or tinted plate, a heavier title): frames and
  sample points of the same text button in each.
- U4. `cancellationAction`, `topBarLeading`, `navigation` alone: x, size and shape at the leading edge; two leading items: shared shape or not.
- U5. On a pushed screen: whether a `cancellationAction` or `topBarLeading` item replaces the back button, stands beside it, or is moved; where
  `navigation` goes (D9).
- U6. `principal` with no title, with an inline title, and with a large title: its frame, its width limit (a flexible view), whether the large
  title stays and whether the bar is 54 or 106; a principal item between two items of unequal width, centered on the bar or on the space left.
- U7. A toolbar in a sheet's stack with `cancellationAction` and `confirmationAction`: both frames in the sheet.
- U8. `bottomBar`: the frames of one, two and three items, with and without `Spacer`, the bar's frame, the content's safe area, and whether the
  bar exists with no `NavigationStack`. `status`: centered or not.
- U9. `keyboard`: whether an item shows with no focused field, its frame above the keyboard, and whether the keyboard's safe area grows.
- U10. `secondaryAction`: whether an item shows in the bar or behind a button, and that button's frame and label.
- U11. A `toolbar` of plain views: the placement and shape, one view and two views.
- U12. A group and a separate item in the trailing place: one shape or two (D2 gives items, not shapes).
- U13. An `if` that turns true and false again: frames and the count of `body` runs of the items.

### Visibility

- U14. Hiding the navigation bar, with the bar named and with no bar named: the bar's presence, `isHidden`, the content's frame and safe area, on the
  root and on a pushed screen, and after popping back.
- U15. Where the modifier takes effect: inside the stack, on the stack itself, or on a sibling; two modifiers that disagree (inner against outer).
- U16. `.visible` on a screen with no title and no item: whether a bar appears.
- U17. Hiding the tab bar from inside a tab's content and from a screen pushed there: the tab bar's frame and the content's safe area.
- U18. A variadic call with no bar: whether it hides the navigation bar (D14).

### Background

- U19. `toolbarBackground` with a color, list at rest: whether the color shows with `automatic`, with `.visible`, and after the list scrolled; the
  region it covers (status area too) and the bar's item shapes over it.
- U20. `.hidden` against `.automatic` over a list scrolled under the bar: sample points in the bar.
- U21. A background on `tabBar` and `bottomBar`; which wins of two styles.

### Title display mode

- U22. `inline` and `large` on the root: bar frame, title frame and the content's start.
- U23. A pushed screen without the modifier below a root that is `inline`, and below one that is `large`; a pushed `large` under an `inline` root
  (D17).
- U24. `inline` on the pushed view against on the stack itself; a change of the mode after mounting.

### Compilation

- C1. Plain views in `toolbar` with `if`/`else`, and a mix of a `ToolbarItem` with a plain view: whether the compiler accepts each.

## Taps, shown on the target only

A tap inside an item's shown frame runs that item's action and no other; a tap on the principal item's button runs it; a hidden bar takes no tap,
and the content under its old place does; a disabled button in the bar runs nothing. These follow the documented roles of the views; no golden
records them.

## Oracle answers

None yet.

## Not probed

All of U1 to U24 and C1.

## Probe coverage

To be written by the probe author, at most 60 public probes: placements and order U1 to U7 (about 20), bottom, keyboard and secondary U8 to U10
(8), content forms U11 to U13 (5), visibility U14 to U18 (10), background U19 to U21 (7), title mode U22 to U24 (6), and compile probes for the
declarations.
