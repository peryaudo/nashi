<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/NavigationView

Spec memo for `NavigationView` with `init(content:)`, the modifier `navigationViewStyle(_:)`, and `StackNavigationViewStyle` with `init()` and `NavigationViewStyle.stack`, as far as the flag sheet of the
first app needs them: a root with `navigationTitle` and one `ToolbarItem` in the default placement. Everything a `NavigationStack` does that this area builds on (the bar, titles, toolbar items, paths,
links) is in [NavigationStack](NavigationStack.md); evaluation and identity in [ViewCore](ViewCore.md) and [Updates](Updates.md); the bar under it in [UINavigationController](../UIKit/UINavigationController.md).
What is left out is in [the gaps file](../../known-gaps/SwiftUI/NavigationView.md).

## Scope

What must match is the frames of bar and content, the structural snapshot, and the `body` counts after each step, for a view mounted in a hosting controller on the iPhone screen of the oracle
(402 by 874 points, compact width), for views whose updates come to rest and for ordinary sizes. The column style and wide environments are out. The set of probes closes after the second review round.

## Sources

Fetched 2026-12-20, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [NV] | S/navigationview |
| [NV.init] | S/navigationview/init(content:) |
| [style] | S/view/navigationviewstyle(_:) |
| [NVS] | S/navigationviewstyle |
| [SNVS] | S/stacknavigationviewstyle |
| [stack] | S/navigationviewstyle/stack |
| [auto] | S/navigationviewstyle/automatic |
| [cols] | S/navigationviewstyle/columns |
| [DNVS] | S/defaultnavigationviewstyle and S/defaultnavigationviewstyle/init() |
| [CNVS] | S/columnnavigationviewstyle |
| [LTA] | `https://developer.apple.com/documentation/uikit/uinavigationbar/largetitletextattributes` and `.../uinavigationbar/titletextattributes` |
| [migrate] | S/migrating-to-new-navigation-types |
| [app] | `apps/clean-architecture-swiftui`, `src/CountriesSwiftUI/UI/CountryDetails/ModalFlagView.swift` (the app's own source, not Apple's) |

All of these are deprecated from 27.3, which is later than the oracle's iOS 26.2; they are current here. `StackNavigationViewStyle` and `stack` are not listed for macOS [SNVS] [stack]; the protocol and
the modifier are [NVS] [style].

## What the first app uses

[app] writes a `NavigationStack`, not a `NavigationView`, and puts `.navigationViewStyle(StackNavigationViewStyle())` on that stack. Its root is an optional view (an `HStack` of a spacer, an image of 300 by 200,
a spacer, made by `Optional.map`), with `navigationTitle` of a string and `toolbar { ToolbarItem { Button } }`. The whole is the content of a sheet. So the case that the app needs most is the modifier on
a `NavigationStack`; `NavigationView` itself is named by the item's goal and is to give the same layout.

## Documented behavior

- D1. `NavigationView` is generic over one `Content` that is a view, and is itself a view [NV]. Its initializer takes a view builder [NV.init].
- D2. With a compact horizontal size class, as on an iPhone in portrait, it is one column that works as a stack: a link pushes its destination, which gets a back button [NV] [NV.init].
- D3. Views of the builder after the first stand for the columns after the first in a multicolumn display; in a regular width they are placeholders for the detail column [NV.init]. What they do in a compact width
  is not said (V4).
- D4. Views shown in it set the title by `navigationTitle` [NV] [NV.init], as in a stack ([NavigationStack](NavigationStack.md), D18 and D19). The toolbar is not named on these pages; that `toolbar(content:)` places items in
  the navigation bar is in [NavigationStack](NavigationStack.md), D24 and D25.
- D5. `navigationViewStyle(_:)` sets the style of the navigation views inside the view it modifies [style] [NVS]. Without it, wide environments show several columns [style]. Its parameter is any value of a type that
  conforms to `NavigationViewStyle` [style].
- D6. `StackNavigationViewStyle` shows one top view at a time [SNVS]; with it a navigation view stays one column also in a wide environment [style]. `NavigationViewStyle.stack` gives that style, and is the form the page
  recommends; `init()` makes the same [SNVS] [stack].
- D7. The protocol has three more conforming types and two more static members [NVS]. `automatic` is a static property of type `DefaultNavigationViewStyle`, offered where `Self` is that type, and
  stands for the default style of the context the styled view is in [auto]; `DefaultNavigationViewStyle` is a struct with a public `init()` [DNVS]. `columns` is a static property of type
  `ColumnNavigationViewStyle`, offered where `Self` is that type, and stands for a style that shows the views as a series of columns [cols] [CNVS]. `ColumnNavigationViewStyle` lists no initializer
  [CNVS]. `automatic` and `DefaultNavigationViewStyle` have the same platforms and versions as the protocol; `columns` and `ColumnNavigationViewStyle` start at iOS 15 and macOS 12 and list neither tvOS nor
  watchOS. All are deprecated from 27.3. `DoubleColumnNavigationViewStyle` stays in the gaps file.
- D7a. The `titled_automatic_style` golden confirms the same initial and longer-settled content tree, frames, label text and body counts as `titled_default`.
- D7b. The `titled_columns_style` golden records the same content tree, frames, label text and body counts as `titled_default` in this compact-width case. Column layout remains outside the item's goal.
- D8. The migration guide replaces a stack-styled `NavigationView` by a `NavigationStack` with no style modifier [migrate]. It does not say that the two lay out or evaluate alike (V1, V2).
- D9. No page says what `navigationViewStyle` does to a `NavigationStack` (V3), nor how the style reaches a navigation view (environment or otherwise) beyond "inside the view".

## How to observe

As in [NavigationStack](NavigationStack.md), "How to observe": mount the view as the root of a hosting controller in a visible window of the screen's size; collect global frames by a `GeometryReader` in the
background of the root's content, written into a `PreferenceKey` keyed by name and kept inside as well as outside the container; record the bar by the walk of public classes (`as? UINavigationController`,
`as? UINavigationBar`) and the labels of titles by the walk of N30 in [UINavigationController](../UIKit/UINavigationController.md); give a toolbar item a color of fixed size whose `GeometryReader` writes its frame
into the probe's object; count the bodies of the owner, the root's content and the item's content. Wait until updates come to rest before each recording. The probes use short titles. The title-label measurements depend on the system font, and the structural snapshot judge reports the width differences listed in the gaps file.

## Oracle answers

The public goldens record the following observations at 402 by 874 points.

### Compilation

- C1, C2. All four compile probes record true, among them `compile_automatic_style` (`.navigationViewStyle(.automatic)`) and `compile_columns_style` (`.navigationViewStyle(.columns)`). `body_kind` records that the associated body type is Never.

### Layout and structure

- V1, V6. `titled_stack_style` and `titled_explicit_style` record a bar at (0,62,402,106), content at (0,168,402,672), and toolbar item at (342,69,40,30). Both record title A and two A labels. In contrast to the documented title behavior in D4, `titled_default` records the same bar and content, but an empty controller title, one space label and no item preference or item body evaluation. A second capture after an additional 0.30 seconds of run-loop driving records the same values and structural snapshot.
- `fixed_flag_content` records centered 300 by 200 content at (51,404), with the toolbar button content at (336,69,40,30). `fixed_flag_default` has the same content frame but the blank bar. Compared with the plain toolbar view at x=342,
  the button label is inset six further points within its capsule. The target uses a ten-point horizontal inset for a button, preserving the four-point inset for plain toolbar views described in NavigationStack U1.
- V2. `untitled_default` and `untitled_fixed` retain the blank large bar; `untitled_default` also records unchanged frames, label, controller count, root and owner counts and snapshot at the longer settle. `untitled_stack_style` has no bar and content begins at y=62. `untitled_toolbar` records a 54-point bar and content starting at y=116, with no title labels.
- V3. `stack_flag_default` and `stack_flag_explicit_style` have identical recorded frames, title, label text and counts; the stack's item body runs twice. The target refreshes the button label when the initial root toolbar transfers into its navigation-bar host (NavigationStack U1).
- V4. `two_builder_children` records only the first child's frame and body, no title and no bar.
- V5. `inner_style` records the same initial blank bar and root frame as the default container.
- S1, S2. The mounted cases record one navigation controller with one controller on its stack. The snapshots record the view hierarchy and the title and label values above. Automatic-style snapshots contain a public UIView enclosing the title and bar decoration; the explicit stack style and NavigationStack snapshots expose the title labels and decoration without that public wrapper.

### Evaluation

- E1. Styled NavigationView cases evaluate owner, root and item once each. Default cases initially evaluate owner and root once with no item evaluation. The longer-settle readings of `titled_default`, `untitled_default` and `title_change_default` still have the same counts.
- E2. `title_change_styled` changes the title from A to B, owner count from one to two, and leaves root and item at one. `title_change_default` retains the blank bar through the additional settled capture, then changes to B with two B labels and the first item evaluation on the owner update; root remains at one and owner becomes two.
- E3. `item_resize` changes the item width from 40 to 50 and x from 342 to 332, with item count two and owner and root still one.

## Widths of the title labels

The differences that most mounted probes show are the widths of the bar's title labels: the large title and the inline title that the bar makes from `navigationTitle` (A, B, or a blank label when the
automatic container has not yet published its title). Their text is set by the bar, not placed by the probe, and the bar draws it in the font of its title text attributes; with no attributes set, that is
the system's title font [LTA]. A label's width follows the advances of its text in that font, and the target has no Apple font (PROMPT.md §2.1.8; the test fonts stand in for it, layer L3'), so a strict comparison of these widths compares
system-font text. The goldens agree in proportion: the oracle's large A (24.0) is about twice its inline A (11.666667), and the target's two widths (24.666667, 12.333333) keep that ratio with another font's advance.

These widths fall under PROMPT.md §7.3. The revised probes take the second approach below. The alternative of setting a test font through the appearance proxy remains unverified:

- The bar's title text attributes (`UINavigationBar.appearance()` or a `UINavigationBarAppearance` with `titleTextAttributes` and `largeTitleTextAttributes`) name a test font of `conformance/fonts/`.
  Whether a SwiftUI `NavigationView` takes the appearance proxy's attributes is not documented. Unspecified: confirm with a probe that sets a test font of a known advance through the proxy and records the
  large label's width of A; the answers are "the test font's advance" or "unchanged from the default".
- The label frames leave the strict snapshot of these probes, and their widths are probed under `SwiftUI/SystemFont` with that directory's tolerance. Note that the blank label (7.333333 against 9.666667)
  and the large B after the title change (22.333333 against 24.666667) differ by more than 2 points and 5%, so even there they would fail; the blank label's width is that of the system font's space.

The revised NavigationView cases with title labels snapshot the top navigation controller's content view, leaving the full hosting hierarchy snapshots in `SwiftUI/SystemFont` under the
`navigation_view_` prefix. The no-label cases retain their full hosting hierarchy snapshots in NavigationView. All original counts, content and toolbar preference frames, bar frames,
controller stack sizes, titles and label texts are still recorded at strict tolerances in NavigationView. The roots and toolbar content draw colors, with no probe-placed text.
The new `titled_automatic_style` and `titled_columns_style` mount and settle the same root as `titled_default`, recording its content tree, frames, label texts and counts; their
oracle readings confirm the default layout in this compact-width case (D7a, D7b). The full hierarchy SystemFont copies have oracle goldens.

## Not probed

Pushing inside a `NavigationView` needs a tap, which no public call on the oracle's host delivers
([TouchEvents](../UIKit/TouchEvents.md)); only the forms of [NavigationStack](NavigationStack.md) by path can be driven, and a `NavigationView` has no path. So pushing and popping are not probed here. The longer-settle readings establish that the initial blank bar persists through the additional 0.30-second interval in the three revised probes. Longer intervals are unprobed. Whether an unrelated owner update or an independently updating child title causes the same transition is unprobed. The minimum capsule width and horizontal label inset for buttons with other ideal sizes, wrapped buttons, and their evaluations when pushed or popped are unprobed.

## Declarations

- Declared before: `NavigationViewStyle`, `StackNavigationViewStyle` with `init()` and the conformance, and `View.navigationViewStyle(_:)`.
- Added for C2: `NavigationViewStyle.automatic` where `Self` is `DefaultNavigationViewStyle`, `NavigationViewStyle.columns` where `Self` is `ColumnNavigationViewStyle`, the struct
  `DefaultNavigationViewStyle` with `init()` and its conformance, and the struct `ColumnNavigationViewStyle` with its conformance and no public initializer. The style values can be constructed. The modifier selects the default style for `automatic` (D7a), and `columns` reaches `nashiUnimplemented` during layout.
- Added with entries: `NavigationView` with `init(content:)`, its conformance to `View` and `body`; `NavigationViewStyle.stack` where `Self` is `StackNavigationViewStyle`. The attribute that [stack]
  shows on the declaration of `stack` belongs to a later compiler and is left out.
- The oracle `body_kind` golden records `NavigationView<Text>.Body == Never.self`. The first compile probe was rejected because direct access to `NavigationView<Text>.body` is unavailable. The body entry is a witness of the `View` requirement and the repaired compile probe accesses it through a generic `View` constraint.

### Which area the entries are under

| Area | Entries |
|---|---|
| `SwiftUI/NavigationView` | `NavigationView`, which is whole: the type, its conformance, `init(content:)` and `body` |
| `SwiftUI/NavigationViewStyle` | the protocol, `stack`, `automatic` and `columns`; the protocol entry stays not transcribed whole, as the item does not list the area |
| `SwiftUI/DefaultNavigationViewStyle` | the type, its conformance and `init()`, without compile probes of their own; `.automatic` is checked by `compile_automatic_style` |
| `SwiftUI/ColumnNavigationViewStyle` | the type and its conformance; `.columns` is checked by `compile_columns_style` |
| `SwiftUI/StackNavigationViewStyle` | the type, whole, as before |
| `SwiftUI/View` | `navigationViewStyle(_:)`, as before |

The entries under `SwiftUI/NavigationView` reference `compile_navigation_view`, which checks the type, one- and two-view builders, conformance and body. `compile_stack_style` checks the style type and static member and both spellings of the modifier on both containers. `body_kind` records whether the associated body type is `Never` without evaluating it.

## Probe coverage

- C1 and body kind: the compile probes and `body_kind`. C2: `compile_automatic_style` and `compile_columns_style` record successful compilation on the oracle; the declarations above let them build on the target.
- V1, V6, S1, S2, E1: `titled_default`, `titled_stack_style`, `titled_explicit_style`, `fixed_flag_default`, and `fixed_flag_content`. The fixed cases use an optional 300 by 200 colored view in a spacer-separated row and a toolbar button, as in the app's root structure.
- V2: `untitled_default`, `untitled_stack_style`, `untitled_fixed`, and `untitled_toolbar` distinguish absence of a title from absence of a toolbar item.
- V3: `stack_flag_default` and `stack_flag_explicit_style` mount the same flag-shaped root in a `NavigationStack` with and without the modifier.
- V4: `two_builder_children` gives only the second view a title and records whether each child evaluates and lays out.
- V5: `inner_style` applies the style on the content inside the builder.
- E2 and E3: `title_change_default`, `title_change_styled`, and `item_resize` record mounting and one state change, including all three body counts and the geometry and title after each step. The revised `title_change_default`, `titled_default` and `untitled_default` add a second capture after a longer settle before any state change.

The mounted probes use UIApplication.windows to save the previous key window. Its documented membership includes hidden and shown app-owned windows (UIKit/FirstAppInventory.md, B1); the target tracks live windows weakly at creation, in creation order for the currently supported normal window level. Ordering across levels and lifetime observations of this application-wide property remain unprobed.

The mounted probes record local and outer preference frames, navigation controller stack sizes and top titles, navigation bar frames and label texts, and the structural snapshots described above after settling the run loop. The previous key window and animation setting are restored on return. The repaired probes use Color(UIColor.blue) for the toolbar color. They record empty arrays with exact comparison and nonempty arrays with geometry comparison.
