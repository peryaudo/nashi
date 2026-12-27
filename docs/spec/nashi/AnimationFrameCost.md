<!-- SPDX-License-Identifier: Apache-2.0 -->
# What a tap costs on a page that comes to rest by itself

Nashi's own behavior; no Apple API behavior is defined here. The case: a full-screen cover in landscape over tabs
with a list, holding a full-screen picture, a second picture over it, controls, a text box whose line a task types
with `Task.sleep`, and three dots that pulse without end once the line stands. A tap goes on to the next line. The
screen is `reader` of `Tests/NashiBuildTests/SwiftUIStillScreens.swift`; the dots there pulse by
`repeatForever`, so that the five seconds of the settled clock after the tap are all frames. An app measured beside
it moves such dots by `TimelineView(.periodic)` and `animation(_:value:)` instead.

## Why such a page took 17 s where the page with a mark took 2 s

The page of [StillScreenCost](StillScreenCost.md) has a mark that `TimelineView` changes at once: a pass each
0.3 s and nothing between. Dots that fade are drawn by the animation clock 60 times a second, and each of those
frames was a whole layout pass: the views of the cover were walked again, and `window.layoutIfNeeded()` walked the
whole window, the covered tabs and list among it, where each view in a scroll view converts its bounds to the
scroll view to find that nothing about its safe area has changed. Coordinate conversion walked the ancestry of
both ends to the root, once for every corner.

## Profile

Both screens on `main` before the change, `full` build. The counts come from lines added to a scratch copy of `main`;
the times from a 4 ms sampler of the process's own processor time (`setitimer`, `backtrace`), since `perf` is not
permitted on the host, taken in the same run. A part's time is its share of the samples of the run's processor time.
The parts overlap, and each is counted wherever it is on the stack. Each tap ends after 5 s of the session's clock.

A tap that shows the next line:

| Part | `reader`, 6.1 s | times | app, 12.9 s | times |
|---|---|---|---|---|
| Frames of the animation clock, whole | 2.3 s | 204 passes | 4.0 s | 178 passes |
| Layout passes (`ViewEngine.render`) | 2.1 s | 247 | 3.1 s | 227 |
| `retainSafeAreaInsets` for the views of the window | 1.8 s | every pass | 4.9 s | every pass |
| of which coordinate conversion | 1.7 s | | 4.6 s | |
| Finding the lines of texts (`Text.layout`) | 0.3 s | 647,000 asked, 160 found (11 ms) | 0.3 s | 585,000 asked, 10 found (1 ms) |
| Measuring widths | under 0.01 s | 480 asked, 40 measured | under 0.01 s | 21 asked, 2 measured |
| Looking up the kept pictures of texts | 0.2 s | | 0.3 s | |
| Evaluating bodies | 0.06 s | listed below | under 0.06 s | listed below |
| Reading and decoding images | none | 0 | none | 0 |
| Painting without a picture asked for | none | 0 pictures painted, 0 resampled | none | 0 and 0 |

| Steps of the clock, by what woke them | `reader`, 245 | app, 237 |
|---|---|---|
| The animation clock's timer (a frame) | 205 | 191 |
| A sleeping task (a letter) | 40 | 33 |
| The timer of a `TimelineView` | 0 | 13 |

| Layout passes, by what asked | `reader`, 247 | app, 227 |
|---|---|---|
| A frame of the animation clock, nothing else changed | 204 | 178 |
| A changed state (the tap, a letter) | 42 | 35 |
| A changed state from a timeline's entry | 0 | 13 |
| Without a change | 1 | 1 |

| Bodies, by view | times |
|---|---|
| `reader` | `Reader` 41, `Button` 205, `WaitingDots` 2 |
| App | `Button` 228, `Menu` 34, scene view 2, `List` 1, four app-defined views 1 each |

All bodies ran in passes of changes of state, none in a frame. The app has no pictures in its build here, so it reads
none.

The tap that opens the page, for what it has beyond that:

| | `reader`, 6.6 s | app, 10.3 s |
|---|---|---|
| Layout passes, of which frames | 251, 204 | 217, 156 |
| Steps of the clock: frames, letters, timeline | 204, 40, 0 | 168, 38, 12 |
| Lines found; widths measured | 322 (19 ms); 77 (5 ms) | 227 (33 ms); 284 (7 ms) |
| Pictures read and decoded | 2, 0.14 s | 0 |
| Bodies | `Reader` 41, `Button` 215, `WaitingDots` 2 | the root and list 2 to 4, the player's 2 or 3, `Button` 353, `Menu` 42 |

Once only, then: the first build of the page's views, the first finding of its lines and the decoding of its two
pictures. The presentation and the turn to landscape are among its few further passes of changes of state.

## What is done

- A frame of the animation clock whose only values on their way are opacities of the `opacity` modifier, drawn
  into layers of their own, sets those layers' opacities and lays nothing out
  (`Sources/SwiftUI/AnimationFrames.swift`). A pass is made as before where anything else is on its way (a frame,
  a color, an offset, a transition), a change waits, the hosting view needs layout, or the faded content holds a
  view, a fade within it, or an effect has taken its layers into a picture. Animations are advanced once for each
  frame and drawing of theirs, as before, so a custom animation is asked as often.
- `CALayer.convert` of a rectangle finds the way between the layers once for its four corners, stops at the
  destination where that is an ancestor, and adds where a layer's map only moves. The additions are those of the
  matrices in their order, so the results are the same numbers.

A frame that lays nothing out no longer reads what a pass reads, such as the value of a `Binding` made with `get:`
that a control on the screen holds; bodies, `GeometryReader`, `Canvas` and `TimelineView` closures ran in no frame
before either, being kept while their inputs are. A custom `Shape`'s `path(in:)` runs in passes only.

## Numbers

Processor time from a tap to its `nashi tree`, `full` build, main and the change in turn on a 32-thread x86-64 host
at a load of 40 to 140, the smallest of three runs:

| Screen | Tap | Before | After |
|---|---|---|---|
| The test's `reader` | opening | 9.6 s | 1.9 s |
| The test's `reader` | next line | 9.1 s | 1.6 s |
| The app | opening | 12.2 s | 3.1 s |
| The app | next line | 11.6 s | 2.5 s |

The session's clock reads the same after each of these taps before and after.

The test holds the count of the work and not a time: in the five seconds after a tap the screen is laid out for
the tap and the letters typed, not for the frames of the dots, while the dots still change between pictures.

## Not done

- A frame that moves or recolors still lays the whole window out.
- A typed letter is a pass of the whole cover, and `window.layoutIfNeeded()` still walks the covered screens.
