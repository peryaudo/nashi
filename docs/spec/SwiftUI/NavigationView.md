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
- D7. The protocol has three more conforming types and two more static members (`automatic`, `columns`) [NVS]; they are in the gaps file.
- D8. The migration guide replaces a stack-styled `NavigationView` by a `NavigationStack` with no style modifier [migrate]. It does not say that the two lay out or evaluate alike (V1, V2).
- D9. No page says what `navigationViewStyle` does to a `NavigationStack` (V3), nor how the style reaches a navigation view (environment or otherwise) beyond "inside the view".

## How to observe

As in [NavigationStack](NavigationStack.md), "How to observe": mount the view as the root of a hosting controller in a visible window of the screen's size; collect global frames by a `GeometryReader` in the
background of the root's content, written into a `PreferenceKey` keyed by name and kept inside as well as outside the container; record the bar by the walk of public classes (`as? UINavigationController`,
`as? UINavigationBar`) and the labels of titles by the walk of N30 in [UINavigationController](../UIKit/UINavigationController.md); give a toolbar item a color of fixed size whose `GeometryReader` writes its frame
into the probe's object; count the bodies of the owner, the root's content and the item's content. Wait until updates come to rest before each recording. Give titles short texts; their widths are under the
tolerance of `SystemFont`.

## Unspecified: confirm with a probe

None of these is recorded yet. Each names the inputs and the answers a probe has to tell apart.

### Compilation

- C1. `NavigationView { … }` with one view and with two, `navigationViewStyle(StackNavigationViewStyle())` and `navigationViewStyle(.stack)` on a `NavigationView` and on a `NavigationStack`, and the type of
  `NavigationViewStyle.stack`: all compile on the oracle, as the pages declare them.
- C2. `navigationViewStyle(.automatic)` and `.columns` compile on the oracle; on the target they are not declared (gaps file), so a probe that uses them fails to compile there by design.

### Layout

- V1. `NavigationView { Color.navigationTitle("T").toolbar { ToolbarItem { fixed color } } }`, with and without `.navigationViewStyle(.stack)`: the frames of the bar, the root's content and the item's content. Candidates: the
  same as `titled_flexible` and `toolbar_titled` of NavigationStack (bar 0, 62, 402, 106; content from 168), or other. Likewise with a content of fixed size (300 by 200 in an `HStack` with spacers, as in [app]):
  centered in the region below the bar, or elsewhere.
- V2. The same without a title: a bar or none, and where the content begins (62 or other), to compare with `untitled_flexible` of NavigationStack.
- V3. A `NavigationStack` built as in [app], with and without `.navigationViewStyle(StackNavigationViewStyle())`: whether any frame, snapshot node or body count differs. Answers: no difference, or a named difference.
- V4. `NavigationView { A; B }` with two views in the compact width: only A shown, both, or B; whether B's `body` is evaluated at all; and the bar's title when only B sets one.
- V5. The style modifier placed on the root's content inside the view rather than on the view: the same result as outside, or not.
- V6. `StackNavigationViewStyle()` and `.stack`: equal results in V1.

### Structure

- S1. The structural snapshot of V1 and V2: the public classes and their frames, and how many `UINavigationController` children and `UINavigationBar` views the walk finds (zero, one), compared with the same
  root in a `NavigationStack`.
- S2. `navigationItem.title` of the top controller, when one is found.

### Evaluation

- E1. Body counts at mounting for the owner, the root's content and the item's content, with and without the style modifier: candidates one each, or more for the content.
- E2. After a change of the owner's state that the title reads (title "A" then "B"): which bodies run again, and the bar's label text after rest.
- E3. After a change of state that only the item's content reads: whether the root's content runs again.

## Not probed

No golden of this area exists yet; nothing above is an oracle answer. Pushing inside a `NavigationView` needs a tap, which no public call on the oracle's host delivers
([TouchEvents](../UIKit/TouchEvents.md)); only the forms of [NavigationStack](NavigationStack.md) by path can be driven, and a `NavigationView` has no path. So pushing and popping are not probed here.

## Declarations

- Declared before: `NavigationViewStyle`, `StackNavigationViewStyle` with `init()` and the conformance, and `View.navigationViewStyle(_:)`.
- Added with entries and trapping bodies: `NavigationView` with `init(content:)`, its conformance to `View` and `body`; `NavigationViewStyle.stack` where `Self` is `StackNavigationViewStyle`. The attribute that [stack]
  shows on the declaration of `stack` belongs to a later compiler and is left out.
- The oracle `body_kind` golden records `NavigationView<Text>.Body == Never.self`. The first compile probe was rejected because direct access to `NavigationView<Text>.body` is unavailable. The body entry is a witness of the `View` requirement and the repaired compile probe accesses it through a generic `View` constraint.

### Which area the entries are under

| Area | Entries |
|---|---|
| `SwiftUI/NavigationView` | `NavigationView`, which is whole: the type, its conformance, `init(content:)` and `body` |
| `SwiftUI/NavigationViewStyle` | the protocol and `stack`; the protocol is not transcribed whole (`automatic` and `columns` are missing) |
| `SwiftUI/StackNavigationViewStyle` | the type, whole, as before |
| `SwiftUI/View` | `navigationViewStyle(_:)`, as before |

The entries under `SwiftUI/NavigationView` reference `compile_navigation_view`, which checks the type, one- and two-view builders, conformance and body. `compile_stack_style` checks the style type and static member and both spellings of the modifier on both containers. `body_kind` records whether the associated body type is `Never` without evaluating it.

## Probe coverage before oracle recording

- C1 and body kind: the compile probes and `body_kind`. C2: `compile_automatic_style` and `compile_columns_style` record successful compilation on the oracle; their absent target declarations are listed in the gaps file.
- V1, V6, S1, S2, E1: `titled_default`, `titled_stack_style`, `titled_explicit_style`, `fixed_flag_default`, and `fixed_flag_content`. The fixed cases use an optional 300 by 200 colored view in a spacer-separated row and a toolbar button, as in the app's root structure.
- V2: `untitled_default`, `untitled_stack_style`, `untitled_fixed`, and `untitled_toolbar` distinguish absence of a title from absence of a toolbar item.
- V3: `stack_flag_default` and `stack_flag_explicit_style` mount the same flag-shaped root in a `NavigationStack` with and without the modifier.
- V4: `two_builder_children` gives only the second view a title and records whether each child evaluates and lays out.
- V5: `inner_style` applies the style on the content inside the builder.
- E2 and E3: `title_change_default`, `title_change_styled`, and `item_resize` record mounting and one state change, including all three body counts and the geometry and title after each step.
- The holdout covers titled mounting with the explicit stack style and a differently sized toolbar item, untitled fixed content, a title change with the shorthand style, and state-driven resizing of a toolbar item. Its public counterparts vary the inputs and record the same observations.

The mounted probes record local and outer preference frames, navigation controller stack sizes and top titles, navigation bar frames and label texts, and the hosting view's structural snapshot after settling the run loop. The previous key window and animation setting are restored on return. The first oracle run recorded the body kind and rejected direct access to the body witness. The two probes that encountered an empty bar-frame array stopped inside ProbeKit because a geometry record requires a number. Their repaired record uses exact comparison for empty arrays and geometry comparison for nonempty arrays.
