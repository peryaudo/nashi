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

## No documentation page

- `AnimationTimelineSchedule.Entries`: S/animationtimelineschedule/entries did not give a documentation page. The type is known only
  as the return type of `entries(from:mode:)` and as a sequence of dates. It is declared with `makeIterator()` returning
  `AnyIterator<Date>`, a choice of Nashi's; its other conformances are unknown.

## Public probes left failing

Each waits for a setup member of another area; the timeline behavior they record is implemented but not judged by them.

- `covered_by_pushed_screen_updates`, `covered_by_sheet_updates`: `Color.blue`, which traps as `ShapeStyle.blue`
  (`SwiftUI/ColorFiles`). `Color(UIColor.blue)` would serve.
- `view_size_and_arrangement`: `View.coordinateSpace(name:)`, which is not declared. Frames taken as `.global` and offset by the
  box's would serve.
