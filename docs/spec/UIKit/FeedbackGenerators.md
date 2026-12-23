<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/FeedbackGenerators

Spec memo for `UIFeedbackGenerator`, `UIImpactFeedbackGenerator`, `UINotificationFeedbackGenerator`,
`UISelectionFeedbackGenerator`, the enumerations `FeedbackStyle` and `FeedbackType`, and the protocol
`UIInteraction` that the generators conform to.

State of this memo (2026-12-23): documentation and the goldens of the thirty public probes under
`conformance/goldens/UIKit/FeedbackGenerators/`.

## Sources

Read 2026-12-23 from developer.apple.com, at most one page per second, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/uikit/...`.
`U` stands for `https://developer.apple.com/documentation/uikit`.

| Tag | Page |
|---|---|
| [FG] | U/uifeedbackgenerator |
| [init] [view] | U/uifeedbackgenerator/init(), /init(view:) |
| [prep] | U/uifeedbackgenerator/prepare() |
| [impact] | U/uiimpactfeedbackgenerator |
| [style] [styleview] | U/uiimpactfeedbackgenerator/init(style:), /init(style:view:) |
| [hit] | U/uiimpactfeedbackgenerator/impactoccurred(), /impactoccurred(intensity:), /impactoccurred(at:), /impactoccurred(intensity:at:) |
| [FS] | U/uiimpactfeedbackgenerator/feedbackstyle, with its five cases and /init(rawvalue:) |
| [notif] | U/uinotificationfeedbackgenerator, /notificationoccurred(_:), /notificationoccurred(_:at:) |
| [FT] | U/uinotificationfeedbackgenerator/feedbacktype, with its three cases and /init(rawvalue:) |
| [sel] | U/uiselectionfeedbackgenerator, /selectionchanged(), /selectionchanged(at:) |
| [UII] | U/uiinteraction, /view, /willmove(to:), /didmove(to:) |

## Declarations

- All four classes are `@MainActor`. `UIFeedbackGenerator` is a subclass of `NSObject` and the other three
  are subclasses of it [FG] [impact] [notif] [sel]. All four conform to `UIInteraction`, which refines
  `NSObjectProtocol` and requires the read-only weak property `view` and the methods `willMove(to:)` and
  `didMove(to:)` [UII]. The generators have no pages of their own for these three members, so their
  entries cite the protocol's pages and take their availability.
- `init(view:)` and `init(style:view:)` are convenience initializers, new in iOS 17.5 [view] [styleview].
- `init()` and `init(style:)` are deprecated at iOS 27.0 in favor of the forms with a view [init] [style].
  The oracle's iOS 26.2 is earlier.
- The pages' sample code writes `UIImpactFeedbackGenerator()` and `UIImpactFeedbackGenerator(view:)`
  [impact], and `UISelectionFeedbackGenerator()` and `UISelectionFeedbackGenerator(view:)` [sel]. So
  the impact class declares an `init()` of its own beside `init(style:)`, and the two subclasses without
  a style inherit `init(view:)`. No page under the two classes is about `init()`; their entries cite
  [init]. Whether `UIImpactFeedbackGenerator()` compiles is for a compile probe to confirm.
- `FeedbackStyle` has `light`, `medium`, `heavy`, `soft` and `rigid`, the last two from iOS 13.0;
  `FeedbackType` has `success`, `warning` and `error`. Both have `Int` raw values and a failable
  `init(rawValue:)` [FS] [FT].
- `impactOccurred(intensity:)` is from iOS 13.0; every form that takes a location is from iOS 17.5
  [hit] [notif] [sel].

## Documented behavior

- B1. `UIFeedbackGenerator` is abstract; an app is told not to create or subclass it [FG].
- B2. `prepare()` readies the haptic hardware for a short time to lower the delay of the next event. It is
  optional, may be called repeatedly, and the system may ignore repeated calls that no event follows
  [prep]. No state it sets can be read through the public API of these classes.
- B3. An event method tells the generator that something happened; the system decides whether a haptic
  plays [hit] [notif] [sel]. The methods return nothing.
- B4. The intensity of `impactOccurred(intensity:)` is described as a value from 0.0 to 1.0 [hit].
- B5. No page says that a generator draws anything.

## Unspecified: the oracle's answers

Probe names are under `UIKit/FeedbackGenerators/`.

- U1. The initializers of the three concrete classes return, with and without a view, for a view in a
  window or in none (`init_without_view_reads_nil`, `init_view_in_window_reads_that_view`,
  `init_view_outside_window_reads_that_view`, `init_style_view_reads_that_view`). The compile probe
  `compile_members_UIImpactFeedbackGenerator` shows that `UIImpactFeedbackGenerator()` compiles.
- U2. `UIFeedbackGenerator()` and `UIFeedbackGenerator(view:)` return a generator whose `prepare()`
  returns (`base_init_prepare_returns`, `base_init_view_prepare_returns`), despite B1.
- U3. `view` reads nil without a view, else the identical view (the probes of U1). It reads nil once the
  last other reference is gone (`view_released_reads_nil`).
- U4. `willMove(to:)` leaves `view` as it was; `didMove(to:)` makes it the argument, nil included
  (`move_calls_on_generator_with_view`, `move_calls_on_generator_without_view`).
- U5. `prepare()` returns once, twice and after an event (`prepare_once_and_twice_returns`,
  `prepare_after_event_returns`).
- U6. The event methods return without `prepare()`, repeatedly, at points inside and outside the view and
  without a view (`events_without_prepare_repeat`, `events_at_points_with_view`,
  `events_at_points_without_view`).
- U7. -1, 0, 0.5, 1, 2, infinity and NaN all return (`intensity_within_range_returns`,
  `intensity_outside_range_returns`, `intensity_nonfinite_returns`).
- U8. The raw values count from zero in declaration order. `init(rawValue:)` gives a value for every
  `Int` tried, keeping the raw value; outside the cases it equals none of them (`feedback_style_raw_values`,
  `feedback_type_raw_values`). The target therefore declares both types as open-raw-value structs, as
  `UIModalPresentationStyle` is.
- U9. The view's subviews, sublayers and pixels stay as they were (`events_leave_view_structure_alone`,
  `events_leave_view_pixels_alone`).
- U10. `init(view:)` and `init(style:view:)` call a subclass's `willMove(to:)` and then `didMove(to:)`,
  once each, with that view, in a window or in none (the `_override_calls` keys of
  `init_view_in_window_reads_that_view`, `init_view_outside_window_reads_that_view` and
  `init_style_view_reads_that_view`).
- U11. Inside those overrides `view` reads nil, before and after `willMove(to:)` calls super and before
  `didMove(to:)` does; it reads the view once `didMove(to:)` has called super. When the overrides skip
  super it reads nil, also after the initializer (the keys containing `_override_reads`, `_view_after`
  and `skipping_super` in the same three probes; impact subclass). So the view is stored only by
  `UIFeedbackGenerator.didMove(to:)`.

The target therefore gives `prepare()`, `willMove(to:)` and the event methods empty bodies: it has no
haptic hardware, and no probe records an effect of theirs (U4 to U7, U9).

## Not probed

- Whether an initializer with a view, or `didMove(to:)`, has effects on the view's interactions; the
  members of `UIView` that would show them are not declared. The target only holds the view weakly.

## Probes

At most thirty public probes. The compile probes the new entries name are shared: one for each class's
new members, one for each class's conformances, and one for `UIInteraction`; nine in all. The entries
that existed before keep their probes under `UIKit/FirstAppInventory`.

## Out of scope

- `UICanvasFeedbackGenerator`, a fourth subclass [FG], is not part of this area.
- The members of `UIView` that hold interactions are not declared here.
- What the hardware plays is not observable in the simulator through the public API.
