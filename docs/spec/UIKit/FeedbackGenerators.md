<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/FeedbackGenerators

Spec memo for `UIFeedbackGenerator`, `UIImpactFeedbackGenerator`, `UINotificationFeedbackGenerator`,
`UISelectionFeedbackGenerator`, the enumerations `FeedbackStyle` and `FeedbackType`, and the protocol
`UIInteraction` that the generators conform to.

State of this memo (2026-12-23): documentation only. The oracle has not been asked about the behavior.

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

## Unspecified: confirm with a probe

Each probe runs in the test app on the main actor. "Returns" means the next statement runs.

- U1. Whether `init()` of the three concrete classes and `init(style:)` for each of the five styles return,
  and whether `init(view:)` and `init(style:view:)` return for a view in a window and for a view in none.
- U2. Whether `UIFeedbackGenerator()` itself, and `UIFeedbackGenerator(view:)`, return a generator or end
  the process, and if they return, whether `prepare()` does.
- U3. What `view` reads after `init()`, after `init(view:)` and after `init(style:view:)`: nil, or the
  identical view. Whether it reads nil once the last other reference to that view is gone.
- U4. What `view` reads after the app calls `willMove(to:)` and `didMove(to:)` itself, with another view and
  with nil, on a generator made with and without a view: unchanged, the argument, or nil.
- U5. Whether `prepare()` returns when called once, twice in a row, and after an event.
- U6. Whether each event method returns without a preceding `prepare()`, repeatedly, and, for the forms
  with a location, for points inside and outside the view's bounds and on a generator made without a view.
- U7. What `impactOccurred(intensity:)` does with -1, 0, 1, 2, infinity and NaN: returns or ends the
  process.
- U8. The raw value of each case of `FeedbackStyle` and `FeedbackType`. Which `Int`s `init(rawValue:)`
  maps to a case, and whether it gives nil or a non-nil value equal to no case for the others (-1, the
  count of cases, `Int.max`). Both tables are finite and must be recorded whole.
- U9. Whether making a generator with a view, preparing it and reporting each event leaves the view's
  subviews, sublayers and drawn pixels as they were.

## Probes

At most thirty public probes. The compile probes the new entries name are shared: one for each class's
new members, one for each class's conformances, and one for `UIInteraction`; nine in all. The entries
that existed before keep their probes under `UIKit/FirstAppInventory`.

## Out of scope

- `UICanvasFeedbackGenerator`, a fourth subclass [FG], is not part of this area.
- The members of `UIView` that hold interactions are not declared here.
- What the hardware plays is not observable in the simulator through the public API.
