<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Sheet

Spec memo for `sheet(isPresented:onDismiss:content:)` on iPhone: a view whose content shows over the screen while a Boolean binding is true, and goes away when the binding turns false.
The memo covers the frames of the presented content, the structural snapshot, the `body` counts after each step, and when `onDismiss` runs. Evaluation and identity are in [ViewCore](ViewCore.md) and
[Updates](Updates.md). Size and place are in [Layout](Layout.md), and a navigation bar inside the content is in [NavigationStack](NavigationStack.md). The parts left out are in
[the gaps file](../../known-gaps/SwiftUI/Sheet.md).

## Scope

What must match: the structural snapshot, the global frames of the presenter and of the sheet's content, the `body` counts, and the calls of `onDismiss` after each step. This holds for views whose
updates come to rest and for ordinary sizes. Feedback that does not come to rest, and non-finite or degenerate input, are outside these limits. At most the probes of the first review round cover them, and the gaps file
names them. The set of probes closes after the second review round. A finding that would need a further probe goes into the gaps file as open.

The binding is the only trigger in scope. Changing it from code needs no touch, so the oracle can record every step. A tap on a button in the sheet is a step of the first app only (see "Recorded by
earlier items").

## Sources

Fetched 2026-12-20, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [sheet] | S/view/sheet(ispresented:ondismiss:content:) |
| [modal] | S/modal-presentations |
| [detents] | S/view/presentationdetents(_:) |
| [trees] | [docs/first-app-trees.md](../../first-app-trees.md), the oracle's recording of the first app, steps `country`, `flag` and `close` |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2): they write `ContentBuilder` where the oracle's SDK has `ViewBuilder`. The declaration on the target keeps `@ViewBuilder`.

## Documented behavior

- D1. The modifier shows a modal view built by the `content` closure while the bound value is `true` [sheet]. SwiftUI watches the condition and presents when it changes. The app does not present
  anything itself [modal].
- D2. `onDismiss` is optional, with `nil` as the default. It runs when the sheet is dismissed [sheet]. The page does not say when it runs relative to the removal of the content, or to the write that caused it.
- D3. The page's example dismisses by setting the bound value back to `false` from a button inside the content [sheet]. So turning the binding false from the app is a dismissal.
- D4. When the user dismisses a presentation, SwiftUI can reset the bound value, because it holds a binding [modal]. Here this applies to interactive dismissal, which is left out (gaps file).
- D5. In a vertically compact environment, such as an iPhone in landscape, a sheet becomes a full-screen cover unless `presentationCompactAdaptation` says otherwise [sheet]. The oracle's portrait
  screen is not vertically compact, so this is out of scope.
- D6. A sheet supports the `large` detent by default [detents]. Other detents are left out.
- D7. No page gives the sheet's frame, its insets, the dimming behind it, or what happens to the presenter's layout while it is shown.

## Recorded by earlier items

[trees] holds the first app on a screen of 402 by 874 points. In step `flag` a tap opened a sheet whose content is a navigation view with a title and a trailing "Close" item. In step `close` a tap on that item closed it.
The recording gives frames and public class names only. Which node is which is inferred from the frames.

| Node in `flag` | Frame |
|---|---|
| a second subtree directly under the window, beside the presenter's | 0, 0, 402, 874 |
| in it, a node larger than the screen (likely the dimming layer) | -402, -874, 1206, 2622 |
| the sheet's container, then two `UIView` and the content, all with the same frame | 0, 62, 402, 812 |
| a node around the container (likely its shadow) | -150, -88, 702, 1112 |
| the bar's background inside the sheet | 0, 62, 402, 122 |
| the bar's upper part, with the inline title and the "Close" capsule | 0, 78, 402, 54 |
| the bar's lower part, with the large title | 0, 132, 402, 52 |
| the capsule of the trailing item | 311, 78, 75, 44 |

Read from this:

- R1. The sheet starts at 62, the top of the safe area of the screen, and reaches the bottom of the screen: 812 high, full width. This is the large detent of D6 on this screen.
- R2. Inside the sheet the bar starts 16 points below the sheet's top (78). Its background reaches up to the sheet's top. So the content sees a top safe area that ends at 78, not at 62. Whether
  a content without a bar has the same inset is G2.
- R3. While the sheet is shown, the presenter's subtree keeps every frame it had in `country`. Only a scroll indicator differs, and the subtree gains one more node of -402, -874, 1206, 2622 as its last child. The frames
  do not show whether the presenter is scaled or dimmed, because a transform is not part of a recorded frame.
- R4. After `close` the tree is the one of `country` again (111 private nodes, the same frames but the scroll indicator): the second subtree under the window is gone.

## Declarations

- `View.sheet(isPresented:onDismiss:content:)` was declared before, with the body `nashiUnimplemented("View.sheet(isPresented:onDismiss:content:)")`. Its entry is in `api-docs/SwiftUI.json` with
  the documented declaration, the availability iOS 13.0 and the page's URL. The item adds no declaration.
- The entry stays under the area `SwiftUI/View`. The item does not transcribe the members of `View` whole, so `tools/api-docs-check --check` needs no change. Its compile probe is
  `SwiftUI/FirstAppInventory/compile_ownership_member_sheet`.
- The type of the modifier's result is opaque, so no page fixes it. A probe that prints the type of a view with a sheet records it, as [WitnessInventory](WitnessInventory.md) does for other views.

## How to observe

- Mount the presenter in a hosting controller that is the root view controller of a visible window of the screen's size, as the probes of NavigationStack do. A presentation needs a controller in a window. If
  none is shown, that is an answer to record, not a reason to skip.
- Turn the binding with no touch: keep the Boolean in an object that the probe holds, and pass `Binding(get:set:)` over it, so that every write by SwiftUI is recorded with its value and order. Count the writes as well as
  the value. Writes that SwiftUI makes on its own are D4 and must show as recorded writes.
- After each change, wait with `ProbeRunLoop` until nothing changes for a while, then record. Presentation and dismissal animate. Record no value from the time in between.
- Steps of every scenario: mount with `false`; set `true`; set `false`. Record after each step and after the mount.
- Frames: in the presenter's content, and in the sheet's content, put a `GeometryReader` in the background and collect global frames by a `PreferenceKey` keyed by name. Keep the last reading inside
  each view, in the probe's object, as well as what arrives at a reader on the presenter's root. Whether the sheet's preferences reach the presenter is G4.
- Content: a flexible `Color`, which fills the region the sheet offers, and a color in a fixed frame (for example 100 by 60). Use no text, so that no system font enters the frames.
  Text that a probe places takes a test font named explicitly. Anything that must stay in the system font is probed under `SwiftUI/SystemFont`.
- Counts: the `body` of the presenter, of the presenter's content, of a view inside the sheet's content, the calls of the `content` closure, and the calls of `onDismiss`. Also record in one shared list the order of
  `onAppear` and `onDisappear` of the sheet's content, the calls of `onDismiss`, and the binding writes.
- UIKit by public API only: `presentedViewController` of the hosting controller (present or not, and the frame of its `view` in window coordinates), its `modalPresentationStyle` as a raw value, the
  number of subviews of the window, and the frame of each. Name no private class.

## Unspecified: confirm with a probe

### Presentation

- P1. Whether the content is built before the binding is true. Possible answers: the `content` closure is not called at the mount, or it is called and nothing is shown.
- P2. After the binding becomes true and the display settles: whether `presentedViewController` is non-nil, how many times the closure and the content's `body` were called (1, or 2 or more), and whether the
  presenter's `body` ran again.
- P3. The `modalPresentationStyle` the presented controller reports: `pageSheet` (1), `formSheet` (2), `automatic` (-2), or another value.
- P4. Setting `true` while the sheet is already shown, and `false` while none is shown: whether anything is presented or dismissed, whether `onDismiss` runs, whether any body runs again.
- P5. Setting `true` and then `false` in the same turn, before anything settles: whether the content is ever built and whether `onDismiss` runs (0 or 1 times).

### Dismissal

- X1. After the binding turns false and the display settles: `presentedViewController` is nil, the content's `onDisappear` has run, and `onDismiss` was called exactly once. Possible counts are 0 or 1.
- X2. The order of the binding write, the content's `onDisappear`, and `onDismiss`. Possible orders: `onDismiss` before `onDisappear`, after it, or only after the animation ends. A record that `onDismiss` has
  run right after the write, before any wait, separates "synchronous with the write" from "later".
- X3. Whether SwiftUI writes the binding itself during a dismissal that the app caused: no extra write, or a write of `false` (D4).
- X4. State inside the content (`@State`) after a dismissal and a new presentation: reset to its initial value, or kept.

### Geometry

- G1. Answer from [trees] only for content under a navigation view: the sheet occupies 0, 62, 402, 812 (R1). For a probe's own content this is still open.
- G2. The global frame of a flexible `Color` as the sheet's content. Candidates: 0, 62, 402, 812 (the whole sheet); 0, 78, 402, 796 (below the 16-point inset of R2); either one also reduced at the
  bottom by the home indicator's 34 points (height 778 or 762). With `ignoresSafeArea()` the frame should match the sheet's.
- G3. The global frame of a fixed 100-by-60 color as the content: centered in whichever region G2 finds. With the region 0, 78, 402, 796 its origin would be 151, 446.
- G4. Whether a preference set in the sheet's content reaches a reader on the presenter's root or outside the hosting controller: yes or no, and the order of the values if yes.
- G5. The presenter's frames while the sheet is shown, compared with before it (R3 for the first app): unchanged or not.
- G6. The environment: whether a value set by `environment(_:_:)` on the presenter, above the `sheet` modifier, reaches the sheet's content. Read with a custom key: the presenter's value, or the default.

### Updates

- U1. A state change of the presenter that the closure captures, made while the sheet is shown: whether the closure and the content's `body` run again (count after settle) and whether the content's frames follow.
- U2. The presenter's `body` count after each step: whether a presentation or dismissal alone, with no state read by the presenter, makes it run again.

### Drawing

No page gives the sheet's corner shape or dimming (D7), and no recording holds either: the layers of the sheet's subtree in [trees] have a corner radius of 0 or a non-finite one where private views shape
themselves. Only pixels of the window, drawn by `drawHierarchy(in:afterScreenUpdates:)` as the pixel probes of SwiftUI/EnvironmentTraits do, can answer these. Plain opaque sRGB colors over the whole
presenter and the whole sheet, in the light and the dark style:

- W1. Whether the drawing shows cut corners at the top and at the bottom of the sheet, and if so the radius and the curve (circular or continuous) at each of the four corners.
- W2. The color of the presenter in the uncovered strip above the sheet, and of what shows through the cut corners. Two presenter channel values give the color and the alpha of a dimming layer.
- W3. Whether the strip is uniform (a shadow of the sheet would vary it with the height) and whether the presenter is drawn scaled or moved there.
- W4. Whether the sheet's own color is unchanged inside it.
- W5. Whether after the dismissal every one of these points has the presenter's color as before the presentation.

Seven public probes draw the whole window at three pixels per point, with a presenter of sRGB (1, 0.5, 0) and a sheet of (0, 0.25, 0.75), both ignoring the safe area.

| Public scenarios | Open points |
|---|---|
| `drawn_corners_light`, `drawn_corners_dark` | W1 and the cut-through part of W2 |
| `drawn_behind_light`, `drawn_behind_dark` | W2–W4: the strip above the sheet and five points inside it |
| `drawn_dismissed_light`, `drawn_dismissed_dark` | W5: the same points before the presentation and after the dismissal |
| `drawn_mask_control` | Whether the drawing keeps the masks of views with a known corner radius of 38, circular and continuous |

For the cut, a probe walks pixel by pixel from each corner and records the distance at which the color first is nearer to the sheet's than to the corner pixel's: along the diagonal (the distance on each axis) and along the lines 1, 4, 8 and 16 points inside both edges.
It does this instead of recording colors at fixed places on the cut, so that no anti-aliased pixel is compared by color. 0 means the corner pixel already shows the sheet, -1 that no such pixel was found. The holdout samples use other colors.

The answers, for the sheet frame 0, 62, 402, 812:

- W1. The two top corners are cut (`drawn_corners_light`, `drawn_corners_dark`): 11 points along the diagonal, and 31.33, 21, 14.33 and 7 points along the lines 1, 4, 8 and 16 points inside each edge.
  The bottom corners are not cut: their corner pixels show the sheet.
- W2. Behind the sheet every channel of the presenter is drawn at 0.8 of its value in the light style and at 0.52 in the dark one: black at an alpha of 0.2 and of 0.48 (`drawn_behind_light`,
  `drawn_behind_dark`). The top corners show the same color.
- W3. The strip has one color at every point sampled, so no shadow shows in it. A uniform presenter cannot show whether it is scaled or moved.
- W4. The sheet's own color is unchanged.
- W5. After the dismissal every point has the presenter's color again (`drawn_dismissed_light`, `drawn_dismissed_dark`).
- `drawn_mask_control`: the drawing keeps masks. A view with a corner radius of 38 is cut by 11 points along the diagonal and by 31.67, 21, 14.33 and 7 points along the four lines, with the circular and
  with the continuous curve alike.

So the target draws the top corners as the smooth corners of `UIBezierPath(roundedRect:byRoundingCorners:cornerRadii:)` with radius 38 ([UIBezierPath](../UIKit/UIBezierPath.md), "Rounded rectangles"): their cuts
are the sheet's recorded ones within a pixel, those of a quarter circle of 38 are 3 points short on the first line. The radius is an inference from the agreement with the control. The dimming and the cut
are drawing only: no view or layer value changes. The dimming's alpha follows the user interface style of the view that holds the sheet, under `overrideUserInterfaceStyle`.

### The picture of the screen

The simulator's picture of the whole screen differs from its offscreen drawing: in the first app's `flag` step (bucket key `shots/mac/549b181107a6e0b776acf2bdf61b64b39a1ec3e628b39c5e1d201efaa4bcfcd4/apps/clean-architecture-swiftui/24a788323d398db2870891fde41a6849c30b49230aae319a8508fadcff080831/flag.png`) the two
bottom corners are cut too, and the dimmed presenter shows in the cuts. The pictures of the steps without a sheet have no such cut, so it is the sheet's shape and not the display's. Read from the edge of the cut in that
picture, the bottom corners fit the same smooth curve with a radius of about 62 points (the same reading gives 38.5 for the top corners). The target takes 62 and cuts the bottom corners only in the picture that
`nashi screenshot` takes; `drawHierarchy(in:afterScreenUpdates:)` and `layer.render(in:)` keep them square (W1). One picture of one screen size fixes the radius; it is a plausible look (ADR-0301), not a matched value.

## Probe coverage

The compile probe checks the omitted callback, an explicit nil callback with multiple builder children, and an explicit callback. The public behavioral probes mount in a visible window and record the window tree, controller existence, style and frame, local and outer preference frames, body counts, environment readings, and the binding and lifecycle journal after each settled step. Animations are disabled for the duration of each scenario and restored afterward, so these records describe the settled presentation rather than the transition.

| Public scenarios | Open points observed |
|---|---|
| `flexible_round_trip` | P1–P3, X1–X3, G1–G2, G4–G5, U2 |
| `fixed_content`, `safe_area_ignored` | G1–G3, G5 |
| `redundant_writes`, `coalesced_writes` | P4–P5 |
| `state_after_reopening` | X4 |
| `captured_revision` | U1 |
| `environment_inheritance` | G6 |
| `navigation_content` | G1, G2 and G5 with a navigation stack without bar items |
| `navigation_bar_geometry` | G1, G2 and G5 with a visible navigation bar and a nontext toolbar item; includes global navigation bar frames and settled presentation and dismissal state |
| `initially_presented` | Presentation from an initially true binding and subsequent dismissal, including closure counts, lifecycle events and writes |

The holdout coverage in SwiftUI/Sheet (under `conformance/holdout/`) repeats the ordinary fixed-size round trip and the captured revision update using different dimensions. All scenarios use colors without text.

## Oracle answers

The public goldens now record these answers:

- P1–P3, X1–X3, G1–G2, G4–G5 and U2 (`flexible_round_trip`): the closure is lazy, presentation evaluates it and its content once, the owner and presenter each run again, and the controller reports formSheet (2). The presenter retains its global frame and its preference reader sees only the root. The flexible content fills the sheet except for the bottom safe area. Dismissal adds a second false binding write, calls onDismiss later than the initiating write and before onDisappear, and removes the controller. The presenter runs again on dismissal but its measured child does not.
- P4 (`redundant_writes`): redundant writes do not present or dismiss a second time. P5 (`coalesced_writes`): true followed by false before layout calls neither the closure nor onDismiss.
- G3 (`fixed_content`): fixed content is centered in the sheet's available safe region, at 151, 421, 100, 60. `safe_area_ignored` records the entire sheet frame when the content ignores safe areas.
- U1 (`captured_revision`): changing the captured revision calls the closure and content body again, and the frame changes to 151, 411, 100, 80.
- X4 (`state_after_reopening`): the content's state resets on reopening.
- G6 (`environment_inheritance`): the presenter's custom environment value reaches the content.
- G1–G2, G5, P3, X1 and X3 (`navigation_bar_geometry`): the toolbar-only navigation stack presents a form sheet at (0, 62, 402, 812). Its visible navigation bar is at (0, 78, 402, 54), the 40-by-30 toolbar item is at (342, 85, 40, 30), and the flexible content is at (0, 132, 402, 708). The presenter keeps its frame (0, 62, 402, 778) throughout. Presentation writes true once, makes the modal visible and leaves the dismissal count at zero. Dismissal leaves no presented controller or visible navigation bars, makes the modal invisible, writes false twice, and calls onDismiss once.
- P1–P3, X1–X3 and U2 for an initially true binding (`initially_presented`): the sheet is already presented at the first settled mount, with one evaluation each of the owner, presenter, root, content closure and modal body. Its form-sheet frame is 0, 62, 402, 812, and the flexible content frame is 0, 62, 402, 778. The root appears before the modal and there are no binding writes at mount. Dismissal leaves the closure and modal counts at one, increases the owner, presenter and root counts to two, writes false twice, calls onDismiss once before modal disappearance, and leaves the presenter-only hierarchy.

## Not probed

Under a client, these are open: a sheet that is presented at launch, several hosts at launch, the value of a new `EnvironmentValues()`, a value the app writes, and a client that attaches or leaves later. A recording of a test app that logs each would settle them. Which property of a view decides the extra evaluation at installation is open: views that differ in one of `@State`, `@StateObject`, an environment read or a published preference, with their counts, would settle it. A binding change without any observable dependency in the presenter and changes to the window size while presented remain unprobed. The former `navigation_bar_content` probe was quarantined after three inconsistent oracle runs. The oracle report recorded only the disagreement, with no golden or individual run records retained in the worktree. Consequently the varying fields cannot be attributed from the available oracle evidence. The replacement `navigation_bar_geometry` has a golden from the matching oracle runs required by §7.2. In this toolbar-specific scenario, body evaluation counts, shared lifecycle event ordering, environment and outer preferences, window subview details and the full hierarchy snapshot remain unprobed. Those broader observations remain in the ordinary sheet probes. The navigation bar frame in a titled sheet remains recorded by [trees].

The drawing is recorded for one SwiftUI sheet on the oracle's screen, drawn by `drawHierarchy(in:afterScreenUpdates:)`. Not probed: a page or form sheet presented through UIKit, a sheet over a sheet (the target
cuts and dims each), a screen of another size or top inset, `layer.render(in:)` of a window with a sheet (the target draws the same), the dimming and the corners during the animations, a sheet whose style is
overridden apart from the window's, and content that reaches past the sheet's bounds (the target clips it). A recording of each would settle it.

`EnvironmentValues.accessibilityEnabled` does not depend on the sheet: see "Accessibility probes" and "Under an accessibility client".

## Accessibility probes

Three public probes record the value read by a view at the hosting root, at the root of a `NavigationStack`, in a pushed view and in a sheet's content. Each records it immediately after each step and after settling,
with every `body` reading and every `onChange` call. "Reading" below means a walk of the window's views, and of any view an element list names, that reads `isAccessibilityElement`,
`accessibilityElements`, `accessibilityElementCount()` and `accessibilityElement(at:)` of each as a `UIView`. After its last step each scenario also records what a new `UIView` with nothing written answers for
the last three (element 0 for the last).

| Public scenarios | What they separate |
|---|---|
| `accessibility_before_any_read` | A push, then a sheet, shown before the probe reads anything, so a value the presentation sets differs from one that reading turns on. Then reading with the sheet up and with a view pushed. |
| `accessibility_read_then_sheet` | Reading first, then presenting and dismissing a sheet. |
| `accessibility_read_then_push` | Reading first, then pushing and popping a view. |

The holdout coverage in SwiftUI/Sheet (under `conformance/holdout/`) repeats reading first, followed by both kinds of presentation in another order.

In all three public goldens the value is false at every reading of every view, before and after a presentation, a push, a dismissal or a reading of the accessibility elements, and no `onChange` call is recorded.
So in the probe host neither a sheet, a push nor that reading turns the value on. An earlier form of the walk, which also read the four members of elements that are not views, gave the same values (the
goldens recorded for that form on 2026-12-22). The plain view answers no list, a count of 0 and
no element at index 0 in all three goldens.

Limits of the observation, none of which a probe can remove:

- A probe cannot start from a process in which nothing has read accessibility. The oracle host runs its snapshot self-test at every launch, before the first probe, and that test reads `isAccessibilityElement`
  and `accessibilityElements` of its own plain views.
- The probes of a launch run in one process, in id order. `accessibility_before_any_read` sorts before every other probe of this area, so it follows no other probe of the area in a run of the area. The first value
  in the other scenarios can depend on the walks that ran before them, if a walk has a lasting effect. No probe can undo such an effect.
- The probes' reading does not ask elements that are not views for their own members: the target declares the four on `UIView` only ([AccessibilityBasics](../UIKit/AccessibilityBasics.md), D1).

## Under an accessibility client

The scenario runner is an accessibility client. `Tests/SheetAccessibilityApp/recorded-trees.json`, the oracle's recording of that app under it, logs the value as follows. The app starts on a root
below `environment(\.accessibilityEnabled, false)`, with a reader outside that write, swaps in a root that writes nothing, and then one below a modifier that writes `false` from `@State`
and whose sheet carries the same kind of modifier.

Views below a write:

- The reader outside the write appears with false and changes to true, during the launch; so does the root below the write.
- A view pushed below the write appears with false and changes to true. The root appears with true after the pop.

Sheets attached to the `NavigationStack` itself, under the literal write:

- The content appears with false and then changes to true. A copy of the value into `@State` in its `onAppear` is false and stays false.
- So it is for a sheet that holds a `NavigationStack`, inside the stack and around it.

Sheets attached to a view inside a screen of the stack (the root screen or a pushed one, under the literal write or the one from `@State`):

- The content appears with true, and a copy made in its `onAppear` is true.
- A sheet's content that writes from `@State` itself copies true above its write, and the view below that write appears with false and changes to true.

The presenter at a presentation:

- The root screen below the write changes to false and back to true when a sheet is presented and, for a sheet attached to it or to the stack, again when it is dismissed.
- A pushed view that presents a sheet records no change. The root screen it covers changes to false and back to true once.

Below the root that writes nothing, the root, a pushed view and a sheet's content appear with true.

So the client's value wins over a write once content is installed, and a sheet presented from inside a navigation screen does not take the presenter's written value, while one attached to the stack does.
Reading the window's elements from inside the app (the probes) does not turn the value on. The last switch of the first app's sheet in [trees] is the second case: that sheet is presented from a pushed view,
and its modifier copies the value in `onAppear`; the root's modifier copies at launch, before the client, and its switch is off.

The target takes a reader of its session for that client: it arrives with a read of the screen that finds it as the read before left it
([SearchableField](SearchableField.md#the-launch-of-a-list-that-is-loaded-written-and-then-queried), whose recordings show the value changing about a
second after the app came to rest). Every host reads false until then. Once it has arrived, content already installed reads the client's true, whatever
the app wrote. A host's first mount, a newly installed navigation screen, and the root screen at a presentation or dismissal then read what the app wrote
until the next turn of the run loop. A sheet presented from inside a screen is handed no write. The unit tests `test_swiftui_accessibility_client`,
`test_swiftui_accessibility_client_under_search_field`, `test_swiftui_written_accessibility` and `test_swiftui_screen_sheet_accessibility` check this.
For each reader of the recorded app the target reads the recorded values in the recorded order; the order of lines between readers differs in places.

Not probed, with the input that would settle each:

- A sheet presented under a write with no `NavigationStack` around the presenting view (the target's takes the write), from a sheet, or from a tab: the same copy and readings in each.
- A sheet attached to the stack while a view is pushed: the readings of the pushed view and of both sheets.
- Other content installed later, such as a branch of an `if` or a list row (the target's reads the client's value at once): each inserted below the write, logging its appearance.
- A write of true without a client's change, and several hosting controllers: the same log under each.

## Evaluations at installation

A `NavigationStack` with a bound path and a registered destination evaluates its root content once more when it is installed, and a sheet's presenter once more at its first update. The recordings show this for
views that store `@State` (the roots of the older sheet probes; `array_bound_round_trip` and `push_untitled` of SwiftUI/NavigationStack). The readers of the three accessibility probes store none and are evaluated
once. No source says which property of a view decides this. The target refreshes only a view that stores `@State`.

## Ended the process

None recorded.
