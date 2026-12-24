<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/TimelineView

The behavior this area covers is in [the memo](../../spec/SwiftUI/TimelineView.md). `S` stands for
`https://developer.apple.com/documentation/swiftui`.

## Not declared

- `TimelineView.Context.invalidateTimelineContent()` (iOS 16), which resets frames the system rendered ahead
  (S/timelineview/context/invalidatetimelinecontent()).

## Left out by the item's goal

- `TimelineScheduleMode.lowFrequency` (declared): nothing on the target asks for it.
- Schedules that an app defines itself: the protocol is declared, but the goal names only the built-in ones.
- Pre-rendering for Always On Display, and watchOS behavior.
- Behavior when the scene is inactive or in the background.

## Waiting for the target

- A virtual clock: the target has none, so a timeline advances with the machine's clock and cannot be advanced by a command.
- A list builds some kinds of rows whether or not they are in view (a custom view around a control, for one). A timeline in such
  a row goes on while the row is scrolled out.

## No documentation page

- `AnimationTimelineSchedule.Entries`: S/animationtimelineschedule/entries did not give a documentation page. The type is known only
  as the return type of `entries(from:mode:)` and as a sequence of dates. It is declared with `makeIterator()` returning
  `AnyIterator<Date>`, a choice of Nashi's; its other conformances are unknown.
