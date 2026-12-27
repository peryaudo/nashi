<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TimelineView

Spec memo for `TimelineView`, `TimelineSchedule` and the built-in schedules: `animation` (with a minimum interval and paused),
`periodic(from:by:)`, `everyMinute` and `explicit(_:)`. The aim is the dates and the cadence that the content closure gets, and
that updates stop when the view leaves the screen. What is left out is in [the gaps file](../../known-gaps/SwiftUI/TimelineView.md).

"Documented behavior" comes from documentation; "Observed behavior" from the goldens under
`conformance/goldens/SwiftUI/TimelineView/`, which decide where the two differ.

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

## Observed behavior

Each line names the public probe that records it.

View:

- O1 (U1). The view takes the size of fixed content and of flexible content. Two views in the closure stand one above the other,
  8 points apart, centered, inside one box (`view_size_and_arrangement`). Inside an `HStack` they stand one above the other in the same way
  (same probe).
- O2 (U3). A write of state that the content reads runs the closure again with the date that was shown (`state_change_between_entries`).
- O3 (U4). `@State` in the content survives the updates and its `onAppear` runs once (`content_state_survives_updates`).
- O4 (U5). After removal the closure does not run and the iterator is not advanced (`removed_view_stops_iterating`). A view put
  back asks for `entries` again and shows a new date (`reinserted_view_asks_again`).
- O5 (U6). The dates stop advancing under a pushed screen (`covered_by_pushed_screen_updates`) and go on under a sheet
  (`covered_by_sheet_updates`) and under `hidden()` (`hidden_view_updates`).
- O6 (U7). `entries` is called once at mount, in normal mode with the current date. A re-evaluation with an equal schedule does not
  call it again, one with a different schedule does. An unbounded sequence is read lazily: three dates after the second has
  arrived (`custom_schedule_calls`).

Which date is shown:

- O7. The first entry is shown at once, even when it is still to come (`explicit_all_future`, `periodic_update_lateness`: an
  update is early by the time to that entry). So is the only entry of a schedule of one date, past or to come
  (`explicit_all_past`, `explicit_all_future`).
- O8. After it, an entry that has arrived is shown only when another entry follows it, so the last entry of a finite schedule is
  never shown unless it is the first. All past: the second to last (`explicit_all_past`, `explicit_unordered_past`); all future:
  the first only (`explicit_all_future`); mixed: the latest past one, then each later one but the last
  (`explicit_past_and_future`, `explicit_unordered_future`). This contradicts D5 and D16.
- O9 (U8). Of the entries 0.3, 0.3002 and 0.3004 s ahead the second is shown and the first is not (`explicit_simultaneous_entries`).
  Updates for `periodic` come less than 0.1 s after their dates (`periodic_update_lateness`).
- O10 (U17). An empty sequence shows the current date (`explicit_empty_sequence`). `entries` gives the dates unsorted and repeated,
  as they were made (`explicit_entries_unchanged`).
- O11 (U2). A `periodic` start in the future: a current date before the start, then the start and the next boundary
  (`periodic_future_start_mount`). A start in the past: the boundaries in turn (`periodic_past_start_cadence_of_dates`).

Cadence:

- O12 (U9). `context.cadence` is `minutes` for every schedule, also with the deprecated initializer, so `cadence <= .seconds` is
  false (`cadence_of_animation_schedules`, `cadence_of_periodic_schedules`, `cadence_of_minute_and_explicit`).

Schedules:

- O13 (U16, U11). `animation` entries begin at the date passed and are 1/120 s apart with no interval, and the interval apart with
  one, also 0.001 and 0, which repeats the date (`animation_entries_from_start`, `animation_entries_tiny_interval`). In a view an
  interval of 0.15 s gives dates whose spacing rounds to 0.1 s: each is the one before plus the interval
  (`animation_interval_spacing`).
- O14 (U12, U13). A paused schedule has no entries (`animation_entries_paused`) and a paused view runs once with the current date
  (`animation_paused_mount`). A view that is
  paused while it runs keeps the very date it showed before the write of `paused`, and that date does not advance; resuming
  shows a new one (`animation_pause_and_resume`).
- O15 (U14). `periodic` begins at `start + n * interval`, with `n` the quotient rounded toward zero, so a date before the start
  gets the boundary after it (`periodic_entries_before_start`, `periodic_entries_between_boundaries`). Each later date is the one
  before plus the interval (`periodic_entries_exact_dates`).
- O16 (U18). A zero interval gives dates that are not numbers, a negative one gives descending dates
  (`periodic_entries_degenerate_interval`).
- O17 (U15). `everyMinute` begins at the whole minute at or before the date, also before 2001, and steps by 60 s
  (`every_minute_entries_rounding`, `every_minute_mounted_date`).
- O18 (U10, U11). In a view, the dates of `animation` with no interval and of `periodic` by 0.001 s ascend, at least 10 of them in
  about 0.3 s (`cadence_of_animation_schedules`, `periodic_mounted_millisecond_interval`).

Scrolled out of view:

- O19 (U19). A `periodic` view in a row of a `List` that is scrolled out of view does not advance while it is away. Scrolled
  back, it shows a current date: with a period of 0.05 s, one no more than 0.06 s before the scroll back
  (`reinserted_view_asks_again`).

## Not probed

The target takes the choice that assumes the least.

- U10, the exact spacing of a view's `animation` dates with no interval: the target draws the entries of 1/120 s, and raises a
  smaller interval of a view to it.
- How updates closer than a frame are joined: the target updates 1/120 s after a date, which gives O9.
- Whether a row of a `List` that is scrolled back asks for `entries` again, and whether a view that other containers scroll out
  of view goes on updating.
- Several views in the closure of a timeline that is a row of a `List`: the target keeps them in one row, stacked as in O1.
- A schedule without entries that replaces another one, other than a paused `animation`: the target keeps the shown date, as in
  O14.
- A schedule other than `animation` with no date to come, under a pushed screen or scrolled away and back: which date the view
  shows on return.
- Dates that are not finite, and endless past dates of an app's own schedule: the target ends the updates at a date that is not
  finite, and works through past dates 65536 at a time.

## Target notes

These are Nashi's own requirements, not oracle answers.

- The time comes from `Date()` and from the run loop's timers and from nothing else, so that a timeline follows whatever clock
  those two read. Which clock that is belongs to the item `NashiHost/VirtualClock`, not to this area.
- A view that has left the screen leaves no timer behind. That is so in a tab that is not shown, and in a row of a
  `List` that is built and not drawn.
- An `animation` schedule that is not paused never comes to rest, so waiting for an app to settle must not wait for it.

## Ended the process

Observed on the oracle: a probe mounted `TimelineView(.periodic(from: Date(), by: interval))` in a `UIHostingController` in a
visible window, first with interval 0 and then with -10, and drove the run loop for 0.3 s each. The probe ran past the oracle's
10 s limit and the host process was ended. The result does not say which of the two mounts hung. General precondition: none can
be given beyond a mounted periodic schedule whose interval is not positive. The same schedules' `entries(from:mode:)` return
(`periodic_entries_degenerate_interval`), and `periodic_mounted_millisecond_interval` mounts a small positive interval.
The target traps when a view mounts a `periodic` schedule whose interval is not positive, NaN among them.

## Timeline dates alongside animating view data

`animation_step_with_schedule_date` records one-second linear animation
of a custom view's `animatableData` alongside a timeline with a 1/30-second
minimum interval. During the sampled interior of the animation, a new
date always accompanied a new value. Some runs had a new value under the
previous date. There were no runs with neither input changed. Dates
advanced by whole schedule intervals and the value never fell.

The most common order with a new date and value was content closure,
data write, body, and Canvas renderer. With a new value alone it was data
write, body, and renderer. These records give event patterns and minimum
counts. They do not give exact frame times or an exact count.

The target's `Animatable` declaration is currently a marker. A custom
view draws the model value directly until the protocol's associated type
and writable data requirement are inventoried and implemented. Drawing
a timeline date and a custom view's animated value together depends on
that implementation.

On the target, when the animation clock already requires a view pass,
a visible built-in animation timeline can consume a timer due as of that
pass's start. It advances the date before building timeline content,
cancels the consumed timer and arms the next one. The timeline and
animation clocks otherwise keep their separate timers.
