<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TimelineView

Spec memo for `TimelineView`, `TimelineSchedule` and the built-in schedules: `animation` (with a minimum interval and paused),
`periodic(from:by:)`, `everyMinute` and `explicit(_:)`. The aim is the dates and the cadence that the content closure gets, and
that updates stop when the view leaves the screen. What is left out is in [the gaps file](../../known-gaps/SwiftUI/TimelineView.md).

No oracle observation of this area exists yet: every statement under "Documented behavior" comes from documentation.

## Sources

Read 2026-12-23, at most one page per second. `S` stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [view] | S/timelineview |
| [init] [init.old] | S/timelineview/init(_:content:)-1mlmj, S/timelineview/init(_:content:)-67h35 (deprecated) |
| [context] [date] | S/timelineview/context, S/timelineview/context/date |
| [cadence] [Cadence] | S/timelineview/context/cadence-swift.property, S/timelineview/context/cadence-swift.enum |
| [default] | S/timelineviewdefaultcontext |
| [schedule] [entries] | S/timelineschedule, S/timelineschedule/entries(from:mode:) |
| [mode] | S/timelineschedulemode |
| [anim] [anim.f] [anim.entries] | S/animationtimelineschedule, S/timelineschedule/animation(minimuminterval:paused:), S/animationtimelineschedule/entries(from:mode:) |
| [periodic] [periodic.entries] | S/timelineschedule/periodic(from:by:), S/periodictimelineschedule/entries(from:mode:) |
| [minute] [minute.entries] | S/timelineschedule/everyminute, S/everyminutetimelineschedule/entries(from:mode:) |
| [explicit] [explicit.entries] | S/timelineschedule/explicit(_:), S/explicittimelineschedule/entries(from:mode:) |

## Documented behavior

### The view and its context

- D1. A `TimelineView` is a container with no appearance of its own. It redraws its content at the dates of its schedule [view].
- D2. The content closure gets a context with `date` and `cadence`. The date is the schedule's date that caused this update [context] [date].
- D3. The first date the closure gets may lie in the past; later dates arrive at their own time [date].
- D4. The cadences are `live` (continuous), `seconds` (about once a second) and `minutes` (about once a minute). They compare with
  `<`, a slower cadence being greater [Cadence] [cadence]. The system may give a cadence slower than the schedule's own rate [view].
- D5. With only past dates, the view shows the last date of the schedule. With only future dates, it draws with the current date
  until the first date arrives [view].
- D6. The current initializer types the closure's argument as `TimelineViewDefaultContext`, which is
  `TimelineView<EveryMinuteTimelineSchedule, Never>.Context`, whatever the schedule is [init] [default]. So `context.cadence`
  has that type's `Cadence`, and `context.cadence <= .seconds` type-checks [view]. The deprecated initializer passes
  `TimelineView<Schedule, Content>.Context` [init.old].

### Schedules in general

- D7. A schedule's `entries(from:mode:)` returns dates in ascending order. The view asks it to learn when to update [entries].
- D8. Entries may precede the start date that was passed. The view then updates at once, with the latest entry not after that date,
  and goes on with the following entries at their times [entries].
- D9. The view picks the mode, `normal` or `lowFrequency`, from the state of the system; the latter is meant for reduced rates,
  as on a watch with the wrist lowered [mode].

### `animation`

- D10. Updates come no more often than the minimum interval. With `nil` the system picks the interval. `paused` stops the schedule
  from producing updates. Both parameters have defaults, `nil` and `false` [anim] [anim.f].
- D11. In low frequency mode the schedule returns no entries [anim.entries].

### `periodic(from:by:)`

- D12. The dates are spaced by the interval, with the phase set by the schedule's start date. The first entry for a given date is
  the start of the interval that contains it [periodic.entries].
- D13. With a start in the past the view updates at once with the most recent boundary, then at each following boundary. With a
  start in the future it updates once with the current date and begins the regular updates at the start date [periodic].

### `everyMinute`

- D14. The first entry is the beginning of the minute that contains the given date; a date already on a minute is its own first
  entry [minute.entries]. The view shows it at once, then updates at the beginning of each following minute [minute].

### `explicit(_:)`

- D15. `entries` returns the sequence it was made with, unchanged, whatever start date and mode are passed [explicit.entries].
- D16. The view updates at exactly those dates and stops changing after the last. All past: one update, with the last. All future:
  the current date until the first. Mixed: the latest past date, then each later one at its time [explicit].
- D17. The page asks for increasing dates with at least one in the future [explicit].

## Unspecified: confirm with a probe

Times are best made relative to a `Date()` read by the probe, and recorded as offsets from it or from the schedule's own start,
rounded, so that a golden does not depend on the wall clock. For `everyMinute` record whether the date is a whole minute and
whether it lies within 60 seconds before the read, not the date.

View and evaluation:

- U1. Size and place: does the view take its content's size, or all that is proposed (content of fixed size in a larger frame)?
  How are two views in the content closure arranged?
- U2. How many times does the closure run at mount, and with which dates (D5 and D13 with a future start: the current date once,
  or also the first entry early)?
- U3. When another state the content reads changes between two entries, is the closure run again, and with the last entry's date
  or a newer one?
- U4. Does `@State` inside the content survive the updates, and do `onAppear` and `onDisappear` in it run once only?
- U5. When the view is removed (`if`): does the closure run again, and is a custom schedule's iterator still advanced? When it is
  put back, is `entries` asked again with a new start date, and which date comes first?
- U6. Does it keep updating while covered by a sheet or by a pushed screen, or under `hidden()`?
- U7. With a custom schedule that records its calls: how often is `entries` called, with what start date and mode, and does a
  re-evaluation of the parent with an equal or a different schedule call it again? Is the sequence read lazily (an unbounded one)?
- U8. How late after an entry's time does the update run? Are entries that have all passed by then skipped to the latest (D8)?

Cadence:

- U9. Which cadence does each schedule give: `animation` with `nil`, 0.5, 1 and 60; `animation` paused; `periodic` with 0.5, 1,
  30, 60 and 3600; `everyMinute`; `explicit` with dates 0.5 s apart and minutes apart? Does it change between entries?

Schedules:

- U10. `animation` with `nil`: the spacing of the dates (1/60 s, 1/120 s or other), and whether a date is the start plus a multiple
  of the interval or the time of the frame.
- U11. `animation` with an interval: are the dates exactly the interval apart, and what is the first date? Is an interval below a
  frame, or zero, raised to the frame's?
- U12. `animation` paused from the start: does the closure run once, and with which date? Do its direct `entries` hold no date or one?
- U13. Changing `paused` from false to true and back through state: which date is shown while paused, and which comes first on
  resume?
- U14. Direct `entries` of `periodic`: for a date before the schedule's start, is the first entry the start or an earlier boundary?
  Is a date on a boundary its own first entry? Does a later entry equal `start + n * interval` bit for bit?
- U15. Direct `entries` of `everyMinute`: a fraction just below a whole minute, a date before 2001, and the step between entries.
- U16. Direct `entries` of `animation`: the first dates from a given start, for `nil` and for an interval.
- U17. `explicit` with an empty sequence: does the content appear, and with which date? With dates out of order or repeated?
- U18. `periodic` with a zero or negative interval (degenerate; one review round only).

## Target notes

The goal is that updates follow the virtual clock: an entry's time comes when the clock reaches it, and a view that has left the
screen leaves no timer behind that would keep the app from settling. An `animation` schedule that is not paused never comes to
rest, so waiting for the app to settle must not wait for it. This is Nashi's own requirement, not an oracle answer.
