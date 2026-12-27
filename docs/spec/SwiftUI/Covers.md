<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Covers

Spec memo for modal presentations on iPhone beyond the plain sheet: `fullScreenCover` and `sheet` with a Boolean and with an item, `presentationDetents` with and without a selection,
`presentationDragIndicator` and `interactiveDismissDisabled`. The sheet with a Boolean at its default detent is in [Sheet](Sheet.md), and `dismiss` with `DismissAction` in
[EnvironmentActions](EnvironmentActions.md). Both memos' recorded answers hold here unchanged and are not repeated as probes. The parts left out are in
[the gaps file](../../known-gaps/SwiftUI/Covers.md).

## Scope

What must match: the global frames of the presented content and of the presenter, the safe area the content sees, the values and order of the binding writes, the calls of `onAppear`, `onDisappear` and
`onDismiss`, and dismissal by the binding, by `dismiss` and by a drag. This holds for ordinary sizes and for updates that come to rest. Single pixels follow PROMPT.md §7.6, "Single pixels in a line of
an app". A sheet that floats over the screen has a soft shadow in the picture where it has one on iOS, and no glass material (ADR-0301). A unit test on the picture of a session finds each drawn part, texts
among them, at its place. At most 60 public probes.

## Sources

Fetched 2026-12-24, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [coverFlag] | S/view/fullscreencover(ispresented:ondismiss:content:) |
| [coverItem] | S/view/fullscreencover(item:ondismiss:content:) |
| [sheetItem] | S/view/sheet(item:ondismiss:content:) |
| [detents] | S/view/presentationdetents(_:) |
| [selection] | S/view/presentationdetents(_:selection:) |
| [detent] | S/presentationdetent, with /large, /medium, /height(_:), /fraction(_:), /custom(_:), /context, /context/maxdetentvalue, /context/subscript(dynamicmember:) |
| [custom] | S/custompresentationdetent, with /height(in:), /context |
| [indicator] | S/view/presentationdragindicator(_:) |
| [disabled] | S/view/interactivedismissdisabled(_:) |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2). They write `ContentBuilder` where the declarations here keep `@ViewBuilder`.

## Documented behavior

### Covers and item presentations

- D1. A full-screen cover is a modal view that covers as much of the screen as possible, shown while the Boolean is true [coverFlag] or the item is non-nil [coverItem]. `onDismiss` is optional.
- D2. `sheet(item:)` and `fullScreenCover(item:)` take a binding to an optional `Identifiable` value. When it is non-nil the system passes the value to `content`, which builds the presented view
  [sheetItem, coverItem].
- D3. If the item changes, the system dismisses what is shown and replaces it with a new presentation built the same way [sheetItem, coverItem]. The pages do not say whether "changes" means the `id`
  or any part of the value.
- D4. The pages' examples dismiss by writing `nil` to the item [sheetItem, coverItem].

### Detents

- D5. A detent is a height at which a sheet rests. A sheet supports only the large detent by default [detents]. With more than one detent in the set, a person can drag the sheet to resize it
  [detents, selection].
- D6. `presentationDetents` sets the detents of the enclosing sheet [detents]. With `selection:` the binding holds the current detent and gives the app control of it; its value should be one of the set
  [selection].
- D7. `large` is the detent at full height. `medium` is about half the screen's height and is inactive when the height is compact [detent].
- D8. `height(h)` has the given height, and `fraction(f)` a fraction of the height [detent]. The page does not say of what; see D9.
- D9. `custom(T.self)` asks `T.height(in:)` for the height. `nil` makes the detent inactive for that context [custom]. The context has `maxDetentValue`, the height the presentation appears in, and reads
  environment values by key path, from where the sheet is shown and not from where the modifier is applied [detent].
- D10. `PresentationDetent` is `Equatable`, `Hashable` and `Sendable` [detent].

### Drag indicator

- D11. `presentationDragIndicator(_:)` takes a `Visibility` and sets the visibility of the drag indicator at the top of a sheet. The page suggests showing it when it is not clear that the sheet can
  resize, or when the sheet cannot be dismissed by gesture [indicator].

### Interactive dismissal

- D12. A person can dismiss a sheet by dragging it down. `interactiveDismissDisabled(_:)`, whose argument defaults to `true`, prevents this and other dismissal by gesture [disabled].
- D13. It may stand on any view inside the presented hierarchy, the top one or a child [disabled].
- D14. It has no effect on dismissal by code, by the binding or by `dismiss` [disabled].
- D15. When a person dismisses a presentation, SwiftUI can reset the bound value ([Sheet](Sheet.md), D4). A drag therefore ends with a write of `false`, or `nil` for an item.

## Recorded by other areas

- Sheet goldens (`flexible_round_trip`): content is built only when presented; the sheet's controller reports formSheet (2); a dismissal by the binding adds a second write of `false`, then
  `onDismiss` runs, then the content's `onDisappear`; the presenter's frames stay ([Sheet](Sheet.md), "Oracle answers").
- EnvironmentActions goldens (`dismiss_cover_order`, `cover_closed_by_binding`): `dismiss` in a cover writes `false` before it returns, then the same order as for a sheet; the cover's controller has
  the style `overFullScreen` and fills the screen ([EnvironmentActions](EnvironmentActions.md), Q7).

## Declarations

In `Sources/SwiftUI/Covers.swift`: `View.sheet(item:onDismiss:content:)`, `View.fullScreenCover(item:onDismiss:content:)`, both `View.presentationDetents`,
`View.presentationDragIndicator(_:)`, `View.interactiveDismissDisabled(_:)`, `PresentationDetent` with its members and `Context`, and `CustomPresentationDetent`. The two forms with `isPresented:` are
declared elsewhere already. The entries of the `View` methods are under `SwiftUI/View`, the rest under `SwiftUI/Covers`; all new entries name the compile probe `SwiftUI/Covers/compile_presentations`.

## How to observe

As in [Sheet](Sheet.md), "How to observe": a visible window of the screen's size, the binding behind a `Binding(get:set:)` that records every write, waiting with `ProbeRunLoop` before each record, global
frames by `GeometryReader` with a preference key, one shared journal of `onAppear`, `onDisappear`, `onDismiss` and writes, no text except in a named test font, and only public API. Give each
presented view a name in the journal that includes its item's id. Record the safe area insets of a `GeometryReader` in the content as well as its frame. A custom detent records every call of
`height(in:)` with `maxDetentValue`.

A drag cannot be delivered by a probe ([TouchEvents](../UIKit/TouchEvents.md)), so no probe covers it. A selection changed from code is the only way a probe moves a sheet between detents.

## Unspecified: confirm with a probe

### Covers

- C1. The global frame of a flexible color as a cover's content, and its safe area insets: the whole screen 0, 0, 402, 874 with insets 62 and 34, or the safe region 0, 62, 402, 778; with
  `ignoresSafeArea()` the whole screen or not. Also where a fixed 100-by-60 content is centered.
- C2. The presenter while a cover is up: whether its frames stay, and whether its `onDisappear` runs when it is covered and its `onAppear` when the cover leaves.
- C3. The same two questions for the presenter of a sheet (the Sheet goldens record frames only), at the large and at the medium detent.
- C4. The order of the content's `onAppear` against the presenter's, `onDismiss` and `onDisappear` on a dismissal by the binding for a cover: the same as a sheet's, or not. Also the style the
  cover's controller reports.
- C5. Whether an environment value and a preference cross a cover as they cross a sheet.

### Items

- I1. A non-nil item set, then `nil`: the writes SwiftUI makes (none, or a second `nil`), and the order of `onDismiss` and `onDisappear`.
- I2. Whether `onDismiss` runs and in which order with `onAppear` and `onDisappear` when the item changes to another `id` while shown: the old content's `onDisappear`, `onDismiss` and the new
  content's `onAppear`, each once or not, and whether SwiftUI writes the binding. For a sheet and for a cover.
- I3. The item changes in a property other than `id` while shown: the content is built again with the new value in the same presentation (its `@State` kept), replaced as in I2, or keeps the old value.
- I4. Item to `nil` and to another value in one turn, and value then `nil` in one turn: what appears and whether `onDismiss` runs.
- I5. An item non-nil at the mount.
- I6. `dismiss` called inside item content: writes of `nil`, and their number.

### Detents

- T1. The sheet's frame as the content sees it for `[.medium]`, `[.height(200)]`, `[.height(500)]`, `[.fraction(0.25)]`, `[.fraction(0.5)]`, `[.fraction(1)]` and `[.large]`: origin, width, height and
  safe area insets. A partial sheet may be inset from the screen's edges and bottom (floating) or reach them; the frame and the frame of a content that ignores safe areas tell which.
- T2. What `maxDetentValue` is on the oracle's screen (for example 812, 778 or 874 minus some margin), and whether `fraction(f)` is `f` times it; whether `height(h)` includes the bottom safe area.
- T3. Values beyond the range: `height(0)`, `height(2000)`, `fraction(0)`, `fraction(2)`. A custom detent that returns `nil`, alone (the sheet falls back to large, or another height) and beside another.
- T4. How often and with which context `height(in:)` is called, and whether a state change of the presenter that changes the height moves the shown sheet.
- T5. Without a selection, which detent of a set of several is shown first: the smallest, or another, for sets written in different orders.
- T6. With a selection: the start at a selection that is in the set; a selection that is not in the set (which height, and whether SwiftUI writes the binding); writes at presentation and at dismissal.
- T7. A selection changed from code while shown: whether the frame follows, which `body` and lifecycle calls run, and whether SwiftUI writes back. A selection outside the set then.
- T8. The set changed while shown, with and without the current detent remaining, and the writes to the selection.
- T9. After a dismissal and a new presentation: the sheet starts at the binding's value, or at the earlier height without a binding.
- T10. Where the modifier stands: on a child of the content, two on nested views with different sets (the outer or the inner wins, or the union), and on the content of a cover (ignored or not).
- T11. Equality of detents: `height(400) == height(400)`, `fraction(1) == large`, two `custom` of one type and of two types.
- T12. Whether the presenter is dimmed behind a partial sheet, by how much, and whether dimming differs between `medium`, a small height and `large`. Read by sample points as in Sheet, W2.

### Drawing of a sheet

- W1. The corner cuts of a partial sheet at its top and bottom, and whether the drawing shows a soft shadow around it (presenter samples at rising distance from its edge, in a light presenter color).
  Where the offscreen drawing shows none, the simulator's picture of the screen decides ([Sheet](Sheet.md), "The picture of the screen").
- W2. The drag indicator for `.visible`, `.hidden` and `.automatic`, with one detent and with two: whether it is drawn, its rectangle relative to the sheet's top, and its color over a plain content.
  Whether it changes the content's frame or safe area.

### Interactive dismissal

- N1. That `interactiveDismissDisabled()` leaves dismissal by the binding and by `dismiss` as recorded without it (D14), for a sheet at both a large and a partial detent.
- N2. Whether the presented controller reports `isModalInPresentation` true with the modifier, on the content and on a child, and false again when the argument turns false.

### Not reachable by a probe

A drag is not observed. The target takes these as its own choice, not as Apple facts, and the unit tests of the item hold them: a drag down far or fast enough from the lowest detent dismisses, with
the write of D15, then `onDismiss` and `onDisappear` in the order recorded for a dismissal by the binding; a shorter one returns the sheet; with several detents a drag ends at the nearest one, counting
its speed, and writes it to the selection; with the modifier of D12 a drag never dismisses and writes nothing to the Boolean or item; a full-screen cover has no drag dismissal.
A recording of a test app under XCUITest that drags, logging the writes and calls, would settle the thresholds and the order.

## Probe coverage

There are 62 public probes, one of them the compile probe. Each behavioral probe mounts in a visible light window with animations off. After the mount and after each settled step it records the journal
since the step before (lifecycle calls, `onDismiss` and binding writes), the values of the states, the presented controller (presence, style, frame) and the last global frame and safe area insets of each
measured view. Steps that call `dismiss`, write the binding or change an item or a selection also record the journal before settling.

| Public probes (prefix or name) | Open points |
|---|---|
| `cover_flexible_round_trip`, `cover_fixed_content`, `cover_ignoring_safe_area` | C1, C2, C4 |
| `cover_environment_preference` | C5 |
| `sheet_presenter_lifecycle_*` | C3 |
| `*_item_round_trip`, `*_item_new_id`, `*_item_same_id_changed`, `sheet_item_reopened`, `sheet_item_nil_then_other`, `sheet_item_value_then_nil`, `cover_item_replaced_and_restored`, `sheet_item_initially_set`, `*_item_dismiss_action` | I1–I6 |
| `detent_*`, except `detent_equality` | T1, T3 |
| `custom_*` | T2–T4 |
| `several_detents_*`, `selection_*` | T5–T9 |
| `detents_*` | T10 |
| `detent_equality` | T11 |
| `dimming_by_detent` | T12 |
| `drawn_partial_edges`, `drawn_partial_surroundings` | W1 |
| `indicator_*` | W2 |
| `large_detent_labeled_image_button` | the frame of an image-only button in a top-trailing overlay of a `.large` sheet; its accessibility label and activation are not observed (below) |
| `large_detent_dismiss_button_hit` | the hit test at the middle of the button of the same overlay, and the button's action, which calls `dismiss`, called from code: its count, the binding's writes and the presentation |
| `disabled_*` | N1, N2 |

The drawing probes read `drawHierarchy(in:afterScreenUpdates:)` at three pixels per point: where the sheet's color starts from each side, the cuts on the diagonal of two left corners, presenter samples
above, beside and below, and the rectangle and middle color of whatever differs from the content near its top.

Some probes go further in one presentation. `detent_height_small`, `detent_height_tall` and `detent_height_zero` change the single height of the shown sheet: 200, 150, 100, 60, 40, 140, 130, 120, 110, 101, 105; 500, 600,
700, 750, 770, 755, 760, 765, 766, 767, 768, 769; and 0, 1, 5, 15, 20, 70, 80, 90, 72, 76. Each also records the frame of a content behind the measured one that ignores safe areas. `custom_call_count` counts the calls of `height(in:)` in each phase by itself (presentation, a state change of the presenter, a selection change, dismissal), first with
one custom detent beside `large` and then with two. `custom_half_of_maximum` presents a second time in a dark window and records the color scheme the detent and the content read.
`selection_starts_in_set` goes on with a height of 30 beside a selected height of 389 and beside a selected `large`. `indicator_visible_medium_sheet` shows the indicator over one
content in the light window; a form that went on in a dark window was quarantined, so nothing records the indicator in a dark one. `dimming_by_detent` draws only the top 152 points,
where its sample points lie.

The holdout coverage in SwiftUI/Covers (under `conformance/holdout/`) repeats, with other sizes, heights, identifiers and colors: a cover with a Boolean and its environment and preference, items with both
presentations (including a change of `id` and of another property, and `dismiss`), single detents, a selection changed from code, custom detents, detent equality, the indicator with the dimming, and
interactive dismissal disabled.

`large_detent_labeled_image_button` walks the accessibility hierarchy through `NSObject` on iOS and through views on Linux, whose `NSObject` has no accessibility members. It has no holdout counterpart. The oracle records the overlay geometry and a presented controller. Neither walk finds the labeled button, so the probe records no hit test or activation and the sheet stays presented.

In `large_detent_dismiss_button_hit`, the window hit test at the geometry marker's center returns a descendant of the sheet's view. Calling the button action from code increments its counter once, writes `false` twice through the presentation binding, and leaves no presented controller. The probe records no touch delivery or accessibility label.

The private Conversations oracle scenario records the image-only dismissal control as a labeled accessibility element with the button trait and a nonempty frame when the sheet is open. The following step taps the control and records the return to the presenter. The scenario does not instrument the action count or binding writes.

## Oracle answers

Recorded on the 402 by 874 point screen (safe area 62 and 34). Names are public probes of this area.

### Covers and items

- C1. A cover's content fills the safe region, 0, 62, 402, 778, with insets 62 and 34, and the whole screen when it ignores safe areas; fixed content is centered on the screen
  (`cover_flexible_round_trip`, `cover_ignoring_safe_area`, `cover_fixed_content`). The controller's style is `overFullScreen` (5).
- C2, C3. The presenter keeps its frames and runs no `onDisappear` or second `onAppear`, under a cover and under a sheet at either height (`sheet_presenter_lifecycle_*`, `cover_*`).
- C4. A dismissal by the binding writes once, then runs `onDismiss`, then the content's `onDisappear`.
- C5. An environment value written around a cover reaches its content (`cover_environment_preference`).
- I1. Item to `nil`: a write of `nil`, `onDismiss`, `onDisappear` (`*_item_round_trip`).
- I2. For a sheet, another `id` runs `onDismiss`, the old `onDisappear` and the new `onAppear`, with no write (`sheet_item_new_id`). A cover runs no `onDismiss`: the content that leaves is
  updated to the new value while it slides off the screen, so its `onDisappear` and its last frame are those of that content (`cover_item_new_id`).
- I3. A change in another property builds the content again in the same presentation, its state kept (`*_item_same_id_changed`).
- I4. `nil` and then another value in one turn is I2; a value and then `nil` shows nothing; another value and the first one back in one turn changes nothing.
- I5, I6. An item set at the mount presents (`sheet_item_initially_set`); `dismiss` in item content writes `nil` at once and once more on closing (`*_item_dismiss_action`).

### Detents

- T1. How a sheet rests depends on the detent's height `h` above the bottom safe area of 34 and on `maxDetentValue`, `m` (778). A floating one is laid out 402 points wide and scaled, to
  `402 - 2d`, `d` points from the sides and the bottom. With `n` = `(h - 76) / 24`, held between 0 and 1: `d` is `28 - 20n` and the content's bottom inset is `34n`, taken down to whole pixels on
  the screen. The content has no other inset, and the card is `h` + 34 high above 100 points and `h` high up to 100.

  | `h` | `d` | Content's bottom inset on the screen | Recorded at | Probes |
  |---|---|---|---|---|
  | up to 76 | 28 | 0 | 0 to 76 | `detent_height_zero`, `detent_height_small` |
  | 80, 90 | 24.667, 16.333 | 5.667, 19.667 | | `detent_height_zero` |
  | from 100 to under `m - 10` | 8 | 34 | 100 to 767 | `detent_height_small`, `detent_height_tall`, `detent_medium` |
  | from `m - 10` | 0 (full width, not scaled) | 34 | 768 to 778 | `detent_height_tall`, `detent_large_only` |

  The two ends of the middle zone (76 and 100) come from the line through 80 and 90, which agrees with every recording up to 76 and from 100. The card is `h` high at 100 and `h` + 34 from 101
  (`detent_height_small`), and a sheet floats at 767 and fills the width at 768 (`detent_height_tall`). With several detents the lowest decides the content's bottom inset at every height: with one of 30 points in the set,
  the taller detent and the large one give none either (`selection_starts_in_set`, `custom_call_count`). The global frames that a geometry reader or accessibility reports inside a floating sheet are
  those on the screen, after the scale. A geometry reader's `size` and local frame there are the layout's, before the scale: no probe records them, and the target takes the layout as laid out
  402 points wide.
- T2. `maxDetentValue` is 778, `fraction(f)` is `f` times it and `height(h)` leaves the bottom safe area out (`custom_half_of_maximum`). `medium` is 1307/3 points high (`detent_medium`).
- T3. `height(0)` rests at 10 points, though 1 rests at 1; `fraction(0)` and a custom `nil` at 0, also beside another detent, where they are the lowest; `height(2000)`, `fraction(1)` and `fraction(2)` are the large
  sheet.
- T4. A custom detent reads the environment's default values, not what is written around the sheet or inside it, but the window's color scheme, and is asked again when the sheet is dismissed (`custom_half_of_maximum`,
  `custom_follows_presenter_state`). The counts of calls of `height(in:)` follow no rule (`custom_call_count`).
- T5–T9. Without a selection, or with one outside the set, the lowest detent shows first. A selection in the set is where the sheet rests; one outside it moves nothing while the shown detent is
  in the set. A removed current detent gives way to the lowest. SwiftUI writes the selection in none of these cases (`selection_*`, `several_detents_*`).
- T10. A child's detents count, the outer of two nested modifiers wins, and a cover ignores them (`detents_*`).
- T11. Detents are equal by kind and value; `fraction(1)` is not equal to `large`; custom ones by type (`detent_equality`).
- T12. The presenter is dimmed as behind a large sheet, at every detent (`dimming_by_detent`).

### Drawing and dismissal

- W1. A floating sheet's corners are smooth ones of radius 38 at the top and 54 on the screen at the bottom (for the 8 point inset), and it casts a soft shadow (`drawn_partial_*`). The target
  draws the shadow of the bars' material.
- W2. The indicator is a pill of 36 by 5 points, 5 below the top, scaled with the sheet, that takes 56.5/255 from what is under it; `automatic` shows it with more than one detent
  (`indicator_*`).
- N1, N2. With `interactiveDismissDisabled` the binding and `dismiss` work as without it, and the controller's `isModalInPresentation` follows the argument (`disabled_*`).

## The target's own drags

A drag past 10 points that is mostly vertical moves the sheet: down, or up when there is more than one detent. At its end the reach is the distance and a fifth of a second more at the drag's mean
speed. A drag down that leaves less than half of the lowest detent dismisses, with one write of `false` or `nil`, then `onDismiss` and `onDisappear`; otherwise the sheet rests at the detent nearest
the reach and writes it to the selection when it is another. A disabled sheet follows a quarter of the way down and never dismisses. A full-screen cover takes no drag.

## The window tree under a cover with images (M14)

`cover_tree_image` and `cover_tree_symbol_button` show the same content as a hosting controller's root and in a
`fullScreenCover(isPresented:onDismiss:content:)`, in portrait and landscape. The content has a colored bar, to which an
`Image(uiImage:)`, or a `Button` labeled by a symbol `Label`, is added and then removed. Each step reads the public views of
the window in their order and, for each image view, its bounds, frame in the window, hidden flag and whether it has no image.
The bar alone is the empty case. Both recordings report no descendants of the classes they track for every
combination of presentation, orientation and content state. In particular, neither configuration records a
public zero-size `UIImageView`.

Each host asks for portrait and records the effective orientation before its first reading, and turns back to portrait
while its window is still shown. Both refreshed recordings report portrait after the first request and landscape
right for the landscape group.

Not probed: which content configuration produces the hidden image view seen in the Reader recording. Neither
probe varies image layout or rendering modifiers, or presents several image-bearing views together.

`cover_overlay_image_transition` toggles a resizable `Image(uiImage:)` in an overlay of a view in a
`fullScreenCover(isPresented:onDismiss:content:)` with a linear animation, with no transition set and with
`.transition(.opacity)`. Before the toggle, during the insertion and the removal and after each it reads the window's
`UIImageView` descendants of that class in order, with their frames in the window, hidden flags and whether they have no
image, and how often the image appeared and disappeared. The recording finds no public `UIImageView` in either case.
The image appears by the insertion sample and disappears between the removal sample and the settled sample in
both cases. This overlay and opacity transition therefore do not reproduce the Reader's hidden image view.

`cover_tree_landscape_menu`, `cover_tree_landscape_list` and `cover_tree_landscape_status_bar` show a cover, turn the screen
to landscape, and read the window's public views and image views before, while and after one thing is toggled in the cover's
content: a `Menu` with a symbol `Label`, a `List` of 30 rows, or `statusBarHidden(_:)`. All three recordings report
landscape right, a presented cover and a hidden status bar at every checkpoint. The menu and status-bar cases
record no descendants of the classes they track. With the list shown, the recording has four row backings,
each 718 by 80 points, and a 3 by 7 point vertical indicator. It records none of these after removing the list.
The three recordings contain no public `UIImageView`.

The indicator in the newly mounted list starts at x 806, inside the trailing safe-area edge at x 812.
This is the initial track. The List rotation recordings instead place the indicator six points from the
window edge when a list already mounted in portrait turns to landscape.
