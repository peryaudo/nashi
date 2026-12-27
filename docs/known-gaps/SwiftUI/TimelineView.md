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

- A timeline whose content is empty at the time, in a row that a list builds but does not draw, goes on while the row is
  scrolled out: the target learns that such a row is out of sight from its content not being drawn.

- `SwiftUI/TimelineView/animation_step_with_schedule_date` waits for
  `Animatable.AnimatableData` and `animatableData` in the public inventory
  and target implementation. The target draws the model value directly,
  so it has no intermediate data writes or joint date-and-value draws.

## No documentation page

- `AnimationTimelineSchedule.Entries`: S/animationtimelineschedule/entries did not give a documentation page. The type is known only
  as the return type of `entries(from:mode:)` and as a sequence of dates. It is declared with `makeIterator()` returning
  `AnyIterator<Date>`, a choice of Nashi's; its other conformances are unknown.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Timeline.swift`:186: Rows of a List whose single child is a TimelineView with a ForEach or several views as content: the target puts them all in one row. Open, not verified against the oracle.
