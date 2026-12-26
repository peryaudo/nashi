<!-- SPDX-License-Identifier: Apache-2.0 -->
# NashiHost/LiveSession known gaps

The area is Nashi's own interface ([SessionRequests](../../spec/NashiHost/SessionRequests.md), "Live stream") and has no
probes.

- A key reaches the focused `UIKeyInput` as text or `deleteBackward()` only. `UIPress` and `UIKey` events, the responder's
  press methods, key commands, modifiers and the return key's `textFieldShouldReturn` are not delivered.
- The picture is the key window's, as `nashi screenshot` writes it; other shown windows are not composed into it.
- A picture costs a whole software rendering of the window at device scale. A screen of a SwiftUI list took 0.7 to
  1.8 seconds on the machine of 2026-12-23, so a client sees a drag in few steps.
- The status bar's time alone starts no new picture: in an app at rest the clients keep the minute of the last
  look until a commit, input, or a client that connects or goes away.
- A SwiftUI view takes one finger at a time.
- `nashi swipe <selector> <direction>` of PROMPT.md §8.1 is not built; only the form with two points is.
- `nashi swipe` is sent the picture every live client gets on arrival, so each swipe costs at least that rendering.
- An explicit `SessionRequestServer` serves no live stream.
- Dragging a scroll view and several fingers are modeled without oracle recordings; see
  [UIScrollView](../../spec/UIKit/UIScrollView.md#dragging) and [TouchEvents](../../spec/UIKit/TouchEvents.md).
- The times a client sends set the touches' timestamps only; `Date()`, timers and `systemUptime` follow the session's
  [virtual clock](../../spec/NashiHost/VirtualClock.md) and do not move by them.
- The window of `nashi view` has one finger: no pinch or other gesture of two, and the mouse wheel does nothing.
- What is done in the window is not recorded: `nashi record` does not exist yet.
- Text from an input method that composes (Japanese among them) goes through GTK's and has no test.
- The toolbar does not mark the appearance, orientation and clock mode in force.
