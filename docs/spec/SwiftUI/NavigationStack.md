<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/NavigationStack

Spec memo for a `NavigationStack` driven by a path, with `NavigationLink` by value and by destination, `navigationDestination(for:destination:)`, `navigationTitle`,
`navigationBarTitle`, and `toolbar` with a `ToolbarItem` in the default placement. The stack of controllers and the bar under it are in
[UINavigationController](../UIKit/UINavigationController.md), evaluation and identity in [ViewCore](ViewCore.md) and [Updates](Updates.md), size and place in [Layout](Layout.md),
a list as content in [List](List.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/NavigationStack.md).

The public goldens now record the path operations and mounted views. The implementation uses the following observations alongside the documented behavior.

## Scope

What must match is the frames of bar and content, the structural snapshot, the path as the app reads it, and the `body` counts after each step, for views whose updates come to rest
and for ordinary sizes. Feedback that does not come to rest, and non-finite or degenerate input, are outside the bound; the gaps file holds them. The set of probes closes after the
second review round.

## Sources

Fetched 2026-12-20, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [Stack] [S.root] | S/navigationstack, S/navigationstack/init(root:) |
| [S.path] [S.data] | S/navigationstack/init(path:root:)-63x0h, S/navigationstack/init(path:root:) |
| [Guide] | S/understanding-the-navigation-stack |
| [Path] | S/navigationpath |
| [P.init] | S/navigationpath/init(_:)-dfls, S/navigationpath/init(_:)-7orbl, S/navigationpath/init(_:) |
| [P.count] [P.append] [P.remove] | S/navigationpath/count, S/navigationpath/append(_:), S/navigationpath/append(_:)-64o0f, S/navigationpath/removelast(_:) |
| [P.codable] | S/navigationpath/codable, S/navigationpath/codablerepresentation |
| [Link] [L.old] | S/navigationlink, S/navigationlink-deprecated |
| [L.value] | S/navigationlink/init(value:label:), S/navigationlink/init(value:label:)-4jswo |
| [L.title] | S/navigationlink/init(_:value:) with -kj9v, -810b2, -91u0d, -9ziux, -6lti0 |
| [L.dest] | S/navigationlink/init(destination:label:), S/navigationlink/init(_:destination:), S/navigationlink/init(_:destination:)-6z03e |
| [L.detail] | S/navigationlink/isdetaillink(_:) |
| [Dest] | S/view/navigationdestination(for:destination:) |
| [title] [titles] | S/view/navigationtitle(_:)-43srq, S/view/navigationtitle(_:)-avgj, S/configure-your-apps-navigation-titles |
| [barTitle] | S/view/navigationbartitle(_:)-7fhkr |
| [mode] | S/view/navigationbartitledisplaymode(_:), S/navigationbaritem/titledisplaymode, S/navigationbaritem/titledisplaymode/automatic |
| [backHidden] [dismiss] | S/view/navigationbarbackbuttonhidden(_:), S/environmentvalues/dismiss |
| [toolbar] [toolbarViews] | S/view/toolbar(content:), S/view/toolbar(content:)-7vdkx |
| [TI] [TI.init] [TC] | S/toolbaritem, S/toolbaritem/init(placement:content:), S/toolbarcontent |
| [TB] | S/toolbarcontentbuilder, with /buildexpression(_:)-76w0r, /buildblock(_:_:), /buildif(_:) |
| [TP] [TP.auto] | S/toolbaritemplacement, S/toolbaritemplacement/automatic |
| [topics] [migrate] | S/navigation, S/toolbars, S/migrating-to-new-navigation-types |
| [W10054] | https://developer.apple.com/videos/play/wwdc2022/10054/ (transcript, "The SwiftUI cookbook for navigation") |
| [trees] | [docs/first-app-trees.md](../../first-app-trees.md), the oracle's recording of the first app's launch |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2): they write `ContentBuilder` for `ViewBuilder` and `ToolbarContentBuilder`. `navigationBarTitle`,
`navigationViewStyle` and `NavigationLink.init(destination:label:)` with a view as argument are deprecated from 27.3, so they are current here.

## Documented behavior

### Stack and path

- D1. A stack shows a root view, or the view pushed last over it. The root cannot be removed [Stack].
- D2. Each element of the path stands for one pushed view, in order from the bottom to the top; an empty path shows the root [Stack] [W10054].
- D3. The path is shared state. Elements that the app adds push views, and elements it removes pop them. Emptying the path returns to the root [Stack] [W10054]. Assigning a path of several elements
  shows the view of the last one, and going back from there shows the one of the element before it [Stack].
- D4. The stack writes to the binding in turn: it adds the value when a link by value pushes, and removes the last one when the user goes back [Stack] [W10054].
- D5. Without a path argument the stack keeps that state itself [S.root] [Stack].
- D6. The path is a `NavigationPath`, for elements of different types [Path] [S.path], or a collection whose elements have one type [S.data] [Guide].
- D7. `NavigationPath` erases the types of its elements. It can be made empty or from a sequence [P.init], counted [P.count], appended to [P.append], and shortened from the end by a number of
  elements, one by default, which must lie between zero and the count [P.remove]. Two paths can be compared [Path]; when they are equal is not said.

### Destinations

- D8. `navigationDestination(for:destination:)` gives the view for the elements of one type. The stack finds the modifier by the type of the element [Stack] [Dest].
- D9. The modifier may stand anywhere inside the stack, also inside a view that was pushed [W10054], but not inside a lazy container such as a list, where it may not be seen [Dest] [W10054]. Several modifiers for different
  types may be there at once [Stack] [Dest].
- D10. What a path element with no matching modifier shows is not said. Neither is which of two modifiers for one type wins.

### Links

- D11. A link by value stores a copy of its value. When activated, it looks for a modifier for the type of the value in the enclosing stack and pushes that view; without one it does nothing [L.value].
- D12. A link whose value is `nil` is disabled [L.value].
- D13. A link by destination pushes the view it was given. The app's path does not change by it [Guide] [L.dest].
- D14. Views pushed by destination lie above all those pushed by value. Pushing a value while such views are shown removes them first [Guide].
- D15. A link outside of any stack typically looks disabled [Guide].
- D16. The label is any view [Link], or a `Text` made from a key or a string [L.title] [L.dest]; a key and a string differ as they do for `Text` ([Text](Text.md), D1 and D2).
- D17. The app decides the look of a link by its label [Link]. No page tells the look of a link outside a list: its font, color, or the space around the label.

### Titles

- D18. On iOS the bar shows the title of the view that is on top of the stack [title] [titles].
- D19. `navigationTitle` and `navigationBarTitle` each take a key, which is looked up, or a string [title] [barTitle]. For a key that cannot be resolved, the page of `navigationBarTitle` says that the key itself is
  shown [barTitle].
- D20. `navigationBarTitle` is said to work only in a visible view inside a `NavigationView` [barTitle]. That page is older than `NavigationStack`; the first app uses it there. The oracle decides (B4).
- D21. The display mode of a title is `automatic` unless set. That takes over the mode of the item before it [mode]. What it gives for the root is not said; [trees] shows a large one.

### Back

- D22. Every pushed view gets a back button in the bar, unless the app hides it [Stack] [backHidden]. With the root on top there is none to use [Stack].
- D23. Going back removes the top view, and the last element of the path if the view came from the path [Stack] [W10054].

### Toolbar

- D24. `toolbar(content:)` puts items into the navigation bar [toolbar]. A `ToolbarItem` holds one view and a placement, which is `automatic` if none is given [TI.init].
- D25. On iOS an item with the automatic placement is at the trailing side of the bar [TP.auto].
- D26. Items that do not fit go to an overflow menu [TP]. This is outside the area.

### Taps

No public call on the oracle's host delivers a tap ([TouchEvents](../UIKit/TouchEvents.md)). The target follows D4, D11 to D14, D22 and D23 here; see "Taps, shown on the target only".

## Recorded by earlier items

[trees] holds the launch of the first app on a screen of 402 by 874 points: a stack with a list, a title, a search field at the bottom and one toolbar item. The recording gives frames and public class names only; which
node is which is an inference from the frames.

| Node | Frame |
|---|---|
| the content | 0, 0, 402, 874: it lies under the bar |
| the bar | 0, 62, 402, 106 |
| its upper part, with the inline title and the items | 0, 62, 402, 54 |
| its lower part, with the large title | 0, 116, 402, 52 |
| the container of the inline title | 162, 88.666667, 78, 20.666667 |
| the capsule of the trailing item | 270.666667, 62, 115.333333, 44: it ends 16 points from the edge |
| the item's content in it | 274.666667, 66, 107.333333, 36: 4 points inside the capsule on every side |

So the root has a large title there with nothing set, the bar has the height that `geometry_large_always` gives for UIKit (106 points; 54 inline, [UINavigationController](../UIKit/UINavigationController.md), N24 to N26), and
the list's first row starts at 168, where the bar ends. Not shown there: a root without a title, content that does not scroll, a pushed view, and the bar's public class.

## Declarations

- Declared before: both initializers of `NavigationStack` for a `NavigationPath`, `NavigationLink.init(destination:label:)` with a view and `init(value:label:)` twice, `NavigationPath` with `init()`, `isEmpty`,
  `append(_:)` twice and `==`, `ToolbarItem.init(placement:content:)`, the part of `ToolbarContentBuilder` that one item needs, and the modifiers named at the top.
- Added with entries: `NavigationStack.init(path:root:)` for a collection, which makes the type whole; `NavigationLink.init(destination:label:)` with a closure, `init(_:destination:)` and `init(_:value:)` for
  a key and a string; `NavigationPath.init(_:)` for a sequence, `count` and `removeLast(_:)`. The public compile probes now exercise them.
- A link by value has two overloads for each form, one for a value that is `Codable` too [L.value]. They differ only in what `NavigationPath.codable` can give later [L.value], which is left out; so both do the same here.
- The string forms of `navigationTitle`, `navigationBarTitle`, `NavigationLink.init(_:destination:)` and `init(_:value:)` are marked as disfavored on the target, as `Text.init(_:)` is, so that a literal makes a key. That a
  literal does so in Apple's SDK is C2.
- `NavigationLink.Body` and `NavigationStack.Body` are no `Never` on the oracle (`body_kind_NavigationLink` and the entries in [WitnessInventory](WitnessInventory.md)); `ToolbarItem.Body` is `Never`.

### Which area the entries are under

`SwiftUI/NavigationStack` keeps the entries of `NavigationStack`, which is whole. The other types go to areas that are not targets:

| Area | Entries |
|---|---|
| `SwiftUI/NavigationLink`, `SwiftUI/NavigationPath` | the type of that name |
| `SwiftUI/ToolbarItem`, `SwiftUI/ToolbarItemPlacement`, `SwiftUI/ToolbarContentBuilder` | the type of that name |
| `SwiftUI/ToolbarContent` | the protocol, and the conformance of `Never` to it |
| `SwiftUI/NavigationViewStyle`, `SwiftUI/StackNavigationViewStyle` | the type of that name. The second is whole, but belongs to the work on `NavigationView`, not to this area |

The modifiers are under `SwiftUI/View`, as before.

## How to observe

- Mount in a hosting controller that is the root of a visible window of the screen's size, as the probes of ViewCore and List do. Put a `GeometryReader` in the background of the root's content and of each destination's content, and collect the
  global frames by a preference keyed by name. Keep the last reading of each name inside the view as well as the value that arrives outside the stack: whether a preference leaves the stack at all is G1. If it does
  not, use the inner readings and say so here.
- Change the path from outside by an object that the probe holds, or by a closure that `body` stores. Use a binding of the probe's own, `Binding(get:set:)`, where the question is what the stack writes: record each write with the count
  of elements.
- A path change may animate. Wait with `ProbeRunLoop` until no change has come for a while, then record. Record no value of the time between.
- Use content of fixed size, such as a color in a frame, and a flexible one (`Color` without a frame), which shows the region the stack offers.
- Reach the UIKit objects by public API only: walk the children of the hosting controller and test `as? UINavigationController`; walk the views and test `as? UINavigationBar`. Record how many there are, the bar's frame, the number
  of controllers, and for the top one `navigationItem.title`. None being found is an answer too. Do not read members of the bar item that trap on the target (the button items, `titleView`, `isNavigationBarHidden`), and name no private class.
- The labels of titles are read by the walk of N30 in [UINavigationController](../UIKit/UINavigationController.md): text, point size, visibility, height. Widths depend on the system font and go under the tolerance of `SystemFont`.
  Give titles short texts.
- A toolbar item's content takes its own frame by a `GeometryReader` and writes it into the probe's object. Use a color of a fixed size, so that no font enters.
- Count the bodies of: the view that owns the path, the root's content, each destination's content, the closure of each destination modifier, the toolbar item's content, a link's label.
- Do not look for recognizers, and call no action of a button of the bar.

## Unspecified: confirm with a probe

### Compilation

- C1. Answer: the public `compile_stack_collection`, `compile_link_overloads` and `compile_path_sequence` goldens establish the successful compilation forms. The added initializers compile as the pages write them, with `Array` and with `NavigationPath` as path, and with a link's value that is `Hashable` only and one that is `Codable` too. The type of a link by value has `Never` as `Destination`.
- C2. Which overload a literal takes in `navigationTitle("a")`, `navigationBarTitle("a")` and `NavigationLink("a", value: 1)`: the key or the string. Distinguished as for `Text`.
- C3. A collection that is not `RangeReplaceableCollection` as path, and an element that is not `Hashable`: rejected.

### `NavigationPath` as a value

- P1. Answer: `path_initial_counts` records counts 0, 0, 3 and empty flags true, true, false. `path_append_remove` records counts 0, 1, 2, 3, 3, 2, 0. `count` and `isEmpty` after `init()`, after `init(_:)` from an empty and from a three-element array, after each `append`, and after `removeLast()`, `removeLast(2)`, `removeLast(0)`.
- P2. Answer: `path_equality` records true, true, false, false, true, false in the order listed below. The type and whether a value was added through a Codable overload participate in equality. `==` for: two empty paths; the same values in the same order; another order; the same number as `Int` and as `Int64` (equal as `AnyHashable`, perhaps not as elements); a path made by `append` and one made by `init(_:)`; a
  value appended as `Hashable` only through a generic function and the same value appended as `Codable`.
- P3. Answer: `path_copy` records independent counts 2 and 3 and equality after removing the extra element. Copies are independent: append to a copy and read the first.
- P4. Answer: `path_remove_negative` records an unchanged count of 1 after removing minus one. `path_remove_boundary` records all three paths empty. This negative removal contradicts the documented nonnegative bound. Each in a probe of its own, since the process may end: `removeLast()` of an empty path, `removeLast(2)` of one element, `removeLast(-1)`.

### Geometry

- G1. Answer: `push_pop_repeat` records preference order root, number1 after pushing; the root keeps its previous frame. Whether a preference set in the root's content, in a destination and in a toolbar item reaches a reader outside the stack; after a push, whether the covered root still contributes; the order of the values.
- G2. Answer: `untitled_flexible` records root frame [0, 62, 402, 778] with no navigation bar. The region of a flexible content with no title: from the safe area's top (62), or from below an inline bar (116); and whether a bar is there at all.
- G3. Answer: `titled_flexible` records a large bar of height 106, starting at 62, and root content starting at 168. The same with a title on the root. Candidates for the top: 116 (inline), 168 (large). Content that does not scroll and a `List` may differ.
- G4. Answer: `safe_area_ignored` records a full-screen content frame (0, 0, 402, 874), while retaining the large navigation bar. The public inset measurements and the declaration of `safeAreaInsets` are specified in [GeometryProxy](GeometryProxy.md). `safeAreaInsets` by the `GeometryProxy` in the root's content, and the frame with `ignoresSafeArea()`: which part of the bar counts as inset. Likewise the bottom (34).
- G5. The place of a content of a fixed size in the region: centered, as in a hosting controller without a stack. A `VStack` of two views likewise.
- G6. Answer: `push_without_root_title` records a 54-point bar and a 17-point title when a titled screen is pushed over an untitled root. `titled_list` records a 106-point bar with only the inline title in its label walk and the first row starting 15 points below the bar. `push_pop_repeat` records a 106-point bar after pushing a titled view; `push_untitled` records a 54-point bar after pushing an untitled view. The region of a pushed view: with a title, without one, over a root with and without a title. `automatic` takes over the mode of the item before (D21); so a pushed view is large under a large root, or inline when the system decides otherwise.
- G7. The frame of the bar by `as? UINavigationBar` in each case of G2, G3 and G6, and again after popping.
- G8. The stack's own size: in a `VStack` beside a fixed view, in a frame of 300 by 400, and by `sizeThatFits(in:)` of the hosting controller. All of the space, or that of the root.
- G9. Answer: `bounded_stack` gives the bar at (51, 261, 300, 106) and the content at (51, 367, 300, 284). `stack_below_sibling` gives the bar at (0, 272, 402, 106), ten points below the 200-point sibling. In `bounded_stack` the large label begins at the already-inset bar origin x=51. A stack in a frame that does not touch the top of the screen (200 points below it): the bar's origin relative to the stack, and whether the 62 points of the status bar still count.
- G10. Answer: `untitled_flexible` has no public descendant views, while `titled_flexible` records two public UILabel descendants followed by a UIView. The structural snapshot of: an untitled root; a titled root; after a push; after the pop back; with one toolbar item. What is there of public classes and frames, and whether the snapshot after a pop equals the first one.

### Pushing and popping by the path

- N1. The path is empty at first, then one element is appended: the frames of both contents, the snapshot, the controllers of the stack (if one is found) and the counts. The pop by `removeLast()`, and a second push of the same element.
- N2. Three elements appended at once, one after another in one run-loop turn, and in three turns: which destinations are evaluated, all three or only the top one, and how often.
- N3. Answer: `initial_multiple` measures the never-shown root at zero size and the two covered fixed destinations centered at the origin; only the top receives its on-screen frame. Its appearance events are root appearing, top appearing, and root disappearing. A path that is not empty at mounting, with one and with three elements: shown at once, or after the first frame; which destinations have appeared at rest.
- N4. Popping from three elements to one, and to none by a new path. A pop of the top and a push in one turn (the last element replaced), and a change of the middle element under an unchanged top.
- N5. Answer: `replace_equal` records no path-owner body evaluation and no additional destination closure evaluations for an equal assignment. The whole path replaced by one of the same count and other values; by an equal one (no evaluation, or one).
- N6. The same with an `Array` as path. Equal frames and counts, or not. A path with the same element twice: two views with state of their own. In `repeat_element` the equal values are pushed in separate turns. Each destination has a state-owned identity so that its action, body count, appearance events and last measured frame are keyed separately. The first instance is mutated before the second push, and the second instance is mutated before the pop. The resulting recordings distinguish the two state lifetimes.
- N7. Answer: the revised `repeat_element` separately mutates the first and second duplicate, recording heights of 40 and 50 respectively and height 40 again after the second is popped. `state_when_value_changes` records a height of 40 after incrementing state, then the same height after replacing the element with another Int. `state_when_middle_changes` keeps the top height of 40 when the middle element changes. The state of the root (a `@State` counter) after a push and a pop: kept. The state of a destination after it was popped and pushed again: new, or kept. The state of a destination when the element below it changes, and when its own element is replaced by another of
  the same type.
- N8. Answer: `push_pop_repeat` records no binding writes at mount or while the owner appends and removes elements. The writes to the binding while the app changes the path: none, or one that confirms it. And the writes at mounting.
- N9. A `NavigationStack` without a path: the frames and the snapshot equal those of one with an empty path.
- N10. Answer: `sibling_destinations` records the second sibling disappearing before the first when their screen is covered; the covered item disappears before the root in `toolbar_push_pop`. `onAppear` and `onDisappear` of root and destination on a push, a pop, and a push of two at once: order, and whether the covered root disappears. Order against the first evaluation of the new body.
- N11. Answer: the revised `repeat_element` retains the covered root’s original frame through several reevaluations with unchanged dimensions. `conditional_destination` also keeps that root’s frame when a missing registration appears. `owner_root_revision` records another root evaluation while covered, with its revised fixed frame centered at the origin. `title_change` and `toolbar_resize` record another root evaluation when their modifier content changes. Counts for an update that has nothing to do with the path: a state of the owner that the root reads, one that only the destination reads, with a destination on top. Whether the covered root is evaluated at once, or when it is shown again.
- N12. The destination's closure captures a state of the owner: after a change, the shown destination has the new value, or the old one.

### Destinations

- T1. Two types in one path (`Int` and `String`), each with its modifier: each element gets its own view.
- T2. Answer: `missing_destination` and `destination_below_registration` retain the unresolved path element and show a controller with no measured destination. Appending a further element leaves the controller count at two, with the longer path intact. `conditional_destination` later resolves a waiting element when the registration appears. An element of a type without a modifier: the snapshot and frames; whether the path keeps the element; and what an element above it, which has a modifier, shows. The system may show a view of its own, which the snapshot tells.
- T3. Answer: `duplicate_modifiers` records number1 from the inner registration; `sibling_destinations` records firstChoice from the first sibling. Two modifiers for one type, the inner and the outer one, and two on sibling views: which of them wins. Mark the destinations by different sizes.
- T4. A modifier inside a pushed view for a type that occurs above it in the path; and for a type that occurs below it.
- T5. Answer: `conditional_destination` records the covered root appearing and disappearing again before the resolved destination appears, with the same path count. The modifier on the `NavigationStack` from outside, and one inside an `if` that is false at first and then true: whether an element that waits for it gets its view.
- T6. Answer: `optional_destination` records the optional registration for an appended Optional<Int>, preserving its type. A path element of a subtype, or an optional: a value appended as `Int?` with a modifier for `Int`, and for `Int?`. Nothing is documented about conversion, so the exact type is expected.
- T7. A custom environment value set on the stack, on the root inside the stack, and on the destination: which of them the destination sees. The modifiers on the root inside the stack are the case to tell.

### Links

- K1. Answer: `value_link`, `destination_link`, and `outside_link` each record the 60 by 30 label centered at (171, 436). The frame and the snapshot of a link with a label of a fixed size, by value and by destination, outside a list: the label's frame alone, or with space around it. Equal to a `Button` with the same label, or not.
- K2. Answer: `link_list_row` records label width 316 and ordinary row width 338, both starting at x=32, reserving 22 points for the disclosure affordance. A link in a row of a `List`: the label's frame, the width offered to it, the row's height, and what the disclosure indicator takes. Against a row without a link in the same list.
- K3. Answer: `outside_link` and `nil_link` record a disabled label. `missing_link` records an enabled label even without a destination. `\.isEnabled` in the label of: a link by value in a stack, one with a `nil` value, one without a matching modifier, a link outside a stack, a link under `disabled(true)`.
- K4. Answer: the bound `value_link`, `destination_link`, `missing_link` and `disabled_link` record two initial label evaluations, whereas `link_font_environment` records one with an unbound stack. Counts: the destination closure of `NavigationLink(destination:label:)` when the link is mounted but not used, and the `body` of a destination passed as a view. The label's count when the path changes.
- K5. The font and color that a label with a `Text` gets, by `\.font` in its environment and by its height with the test font: changed by the link, or not.

### Titles

- B1. With `navigationTitle("a")` on the root: the top item's `title`, the labels with text, size and visibility, the bar's frame. After a push to a destination with a title "b" and after popping.
- B2. The title taken from a state, changed while shown: the new text, and the counts. The title removed by a condition, and set again: the height of the bar follows, or stays.
- B3. Answer: `nested_titles` records Inner and `sibling_titles` records First. Two `navigationTitle` in one screen: an inner and an outer one, and two on siblings in a `VStack`. First, last, inner or outer wins.
- B4. `navigationBarTitle("a")` inside a `NavigationStack` against `navigationTitle("a")`: the same record, or nothing at all (D20). Both on one view.
- B5. Answer: `outside_title` records an untitled stack and no bar, and `title_without_stack` records no navigation controller or bar. `navigationTitle` on the `NavigationStack` from outside, and without any stack: no effect, and equal frames to a view without it.
- B6. Answer: `empty_title` records no bar and the same content frame as `untitled_flexible`. The empty string as title against no title: the bar's height.
- B7. Answer: `mixed_types` records an empty hidden 17-point label of zero height after pushing an untitled registered destination over the titled destination. The hidden label remains after popping back to the titled destination. `destination_capture_revision` and `replace_equal` also record an extra hidden zero-height label after an update on an initially presented destination; the timing and reuse conditions of that label remain unprobed. `optional_destination`, `missing_destination` and `push_untitled` record no labels on their first push. The text of the back button in the bar's labels, when the root has a title and when it has none. In UIKit no text is shown for an implicit title (N30 there).
- B8. A key with an interpolation, `navigationTitle("n \(3)")`: the text.

### Toolbar

- U1. The initial root toolbar item has appearance, disappearance and appearance events in `toolbar_titled`; `toolbar_two_modifiers` records the two items appearing, disappearing in reverse order, then appearing again. Answer: `toolbar_small` gives a 10-point square at (359, 79), `toolbar_titled` gives (342, 69, 40, 30), and `toolbar_wide` gives (282, 74, 100, 20). The content is centered in a capsule of at least 44 points with 4-point margins. One item with a color of 40 by 30 in an untitled and in a titled root: its global frame. From [trees] the trailing edge of a capsule 44 points high lies at 386, with 4 points around the content; whether that holds for a small view, and whether the content is
  centered in it, is open. Contents of 10 by 10 and 100 by 20 show the least size of the capsule.
- U2. Answer: `toolbar_two_modifiers` gives the first item at (349, 74, 30, 20) and the second at (290, 74, 40, 20), placing them from trailing to leading. Two modifiers with one item each, on one view and on the root and its child: both are shown or one, in which order, in one capsule or two.
- U3. Answer: `toolbar_flexible` gives a frame (20, 66, 362, 36), and `toolbar_tall` gives (342, 44, 40, 80). The size proposed to a flexible view in an item, and the result for a content higher than the bar (80 points).
- U4. Answer: `toolbar_push_pop` records the covered root item at (342, 7, 40, 30) after a push, and its on-screen placement again after a pop. `toolbar_destination` records one appearance of a newly pushed item. On pop its last locally observed frame moves to y=7, and the destination disappears before its toolbar item. An item on the root after a push of a view without items: gone, or kept. An item on the destination likewise; after popping.
- U5. Answer: `toolbar_resize` records another root evaluation and changed item geometry when the owner changes the item width. An item whose content reads a state of the owner: after a change, its new size, and the counts of owner, item and root content.
- U6. Whether the item changes the region of the content: not expected, since the bar keeps its height.
- U7. Answer: `toolbar_outside` records a measured 40 by 30 item at (-20, -15) whose preferences leave the modifier, with no bar. `toolbar` outside of a stack: nothing is shown, and the content's frame stays.
- U8. The environment in an item: a custom value set outside the stack and one on the view that has the modifier.

## Taps, shown on the target only

Unit tests written after the documentation; never reported as matching the oracle. Each reads the path, the frames and the top title after a tap injected through the host.

- A tap on a link by value appends the value to the bound path by one write and shows the destination (D4, D11).
- A tap on a link by destination shows the view and leaves the path as it is (D13).
- A tap on a link with a `nil` value, and on one without a matching modifier, changes nothing (D11, D12).
- A tap on the back button removes the last element by one write and shows the view below (D23). Over a view pushed by destination it removes that view and leaves the path (D13, D23). The target removes the displayed unresolved element and its unpresented suffix by one write so that a single back action returns to the preceding presented screen; this last case is not observed by the oracle.
- A value appended by the app while views pushed by destination are shown removes these first (D14).

## Not probed

- The public and holdout source sets now observe path construction, equality and mutation, the mounted stack's content and bar geometry, path pushes and pops, destination lookup, link labels, titles and default toolbar content. The holdout samples path value operations, fixed and bounded stack geometry, pushes and pops, batched and sequential changes, initial and replaced paths, mixed destination types, a disabled link, title changes and legacy titles, and toolbar geometry and updates. These are sampled from the corresponding public behaviors with alternate inputs. The public goldens are present.
- C2 remains open for a plain literal's overload selection. The compile probes exercise explicit key and string arguments and the interpolation probe records the rendered title. C3 requires a compiler-rejection observation, which the successful-build probe runner does not supply.
- K5 records whether the label has an environment font; the color and test-font height remain open. The link-by-destination view is mounted without activating it, so its body count is observed without a tap.
- P4: `path_remove_negative` received a golden. The other invalid removals ended the process, as recorded below.

## Ended the process

- `NavigationPath.removeLast()` on an empty path ended the oracle process with a fatal error attempting to remove one item from zero.
- `NavigationPath.removeLast(2)` on a path containing the single `Int` value 1 ended the oracle process with a fatal error attempting to remove two items from one.
- For either call the requested number must not exceed the path count. The invalid calls were discarded using the conformance tool. `path_remove_boundary` observes zero removal on an empty path, one removal on a single-element path, and two removals on a two-element path.

The first oracle run also found that ProbeKit rejects empty geometry records. The affected probes now preserve empty observations as value records and retain geometry records for nonempty measurements.
- A simultaneous path mutation and change of a retained destination closure’s captured input is unrecorded. Change both the bound path and a revision captured by the destination modifier in one turn; record the retained destination’s closure count and measured content.
- The empty hidden label observed in `mixed_types` when a titled pushed destination is covered has not been observed on a longer untitled sequence or after returning all the way to the root. For an initially nonempty titled path, separate the cache’s behavior on an equal assignment from that on a later settled observation without an assignment by recording labels at both steps. Record the bar label text, sizes and visibility after pushing two untitled registered destinations over a titled pushed view, then popping to the root.
- D14 and what a pop by the path does to views pushed by destination: such views come only by a tap, so no probe can make them. A value link of another type inside a stack bound to an array also lacks a tap observation; for example, activate a String link with an Int-array binding and record the array, the presented view, and any writes.
- The overflow of items (D26), the look of the bar and of the capsule, and frames during a transition.

### Conditional scrolling content and safe-area chrome

The first-app oracle tree (`docs/first-app-trees.md`) places the navigation bar at y = 62 despite an
outer ignoresSafeArea, with the expanded title in the list subtree. The public
`titled_list` golden records the scrolling title placement for a direct list,
and `safe_area_ignored` records the bar at y = 62 with height 106. Preserve
the scrolling-list layout property through an implicit container with a single
visible scrolling list and calculate the bar and content region against the
host safe area, while the enclosing container extends to the host bounds.

Not probed: a conditional list with an outer ignoresSafeArea on a host with
nonzero horizontal insets, or a navigation stack whose proposed frame lies
entirely outside the safe area.

### Resting material under a toolbar

The `launch` step of `apps/clean-architecture-swiftui/recorded-trees.json`
records the large-title block in the scrolling list at y = 116 with height
52, and its 34-point label at y = 119.666667. The public top material image
has frame (-120, -166, 642, 332), alpha 0.01 and is not hidden. The bottom
image has frame (-120, 738, 642, 272). The two fills precede each image.
The public goldens `titled_list` and `SystemFont/resting_first_screen_chain`
record a hidden zero-frame top image on a short list. The
`SystemFont/arriving_search_list_*` goldens show that a toolbar item with
content, not the replacement of the screen's first content, makes the image
visible on a short large-title list
([observations](SearchableField.md#upper-material-image-of-a-short-list)).
That is the rule for the stack's first screen. The step `country` of the
recording above shows the same visible image on a pushed screen whose short
list, without a search field, replaced its first content. Off the first
screen the target retains that replacement context as an inference for the
material activation, with or without a search field. The independent
transition and variations of it are listed as unverified in
[NavigationTitleInAppRoot](../../known-gaps/SwiftUI/NavigationTitleInAppRoot.md).

### First-screen title width and outer safe area

The first-app launch tree (`docs/first-app-trees.md`) records both an inline
and an expanded title label. The existing `UIKit/SystemFont/navigation_font_labels_large_to_inline`
recording demonstrates that a label's font gives fractional sizes through
`NSString.size(withAttributes:)`, while its actual frame is rounded for the
screen. The `SwiftUI/SystemFont/navigation_title_width_*` probes obtain the
fonts of the actual `UILabel`s whose text matches the stack's title, without
assuming either font's name or weight. They record point size, global label
frame, hidden state, alpha, and the unrounded text measurement for the title.
The `ascii` case measures all 95 printable ASCII characters in both fonts;
the five `pairs` cases partition the ordered pairs of the same selected set
of upper- and lowercase letters, digits, punctuation and space, including
common kerning and ligature candidates. `words` measures longer strings with
mixed widths, spaces, punctuation, and numbers; single narrow and wide titles,
`AV`, `To`, `fi`, and longer titles provide independently rounded label
frames. The recordings can distinguish a model that sums individual advances
from one with pair adjustments, and screen rounding from font advance. The
recordings now give the full 95 single-character advances, and 676 ordered
pairs from a 26-character subset. They establish that pair adjustments are
necessary: the large title font's `AV` pair is 2.988281 points narrower than
the sum of its individual advances, and the inline font's pair is 1.079101
points narrower. The `navigation_title_width_countries` oracle gives raw
advances 155.282715 and 77.478603, rounded to label widths 155.333333 and
77.666667. Summing its individual advances happens to give those raw values,
but the pair recordings omit six of that title's eight adjacent pairs and
most of printable ASCII's 9025 ordered pairs. An additive model alone is
contradicted by the recorded pairs. The remaining pairs and longer-context
shaping are not established, so no partial pair lookup is installed.

The existing `safe_area_ignored` probe places the modifier on the stack's
content. The first-screen composition also raises the question of an outer
modifier. Four `SwiftUI/SystemFont/conditional_stack_safe_area_*` probes mount
identical conditional stacks with either a two-link titled searchable,
refreshable list or a titled fallback color. Each branch has a respected and
an ignored outer safe-area case. They record global frames and each geometry
reader's safe-area insets for the outer wrapper, stack, list and rows or
fallback, as well as navigation bar, title frames, title visibility, host view
insets and hierarchy. These comparisons distinguish whether the outer modifier
changes the navigation bar and title placement, the content's safe region, or
both. The four recordings now show the same bar at [0, 62, 402, 106]
regardless of branch and outer modifier. The list's measured content is
[0, 168, 402, 620] with insets [168, 0, 86, 0], and the fallback's region
is [0, 168, 402, 672] with insets [168, 0, 34, 0]. Only the measured stack
changes from the safe rectangle [0, 62, 402, 778] to the full window
[0, 0, 402, 874]. The target judge reaches title frame width comparisons
in all four cases without earlier geometry differences.

### Title accessibility fields

The first-app oracle tree records navigation title labels with accessibility
header traits and a title-sized accessibility frame. The public
`SwiftUI/SystemFont/navigation_title_accessibility_*` probes isolate expanded
and inline navigation titles with full-screen and nonzero-origin windows.
They record the public UILabel's text, point size, visibility, root frame,
accessibility-element flag, label, value, raw traits and accessibility frame,
including title labels which are not currently accessibility elements.
Comparing the two window origins establishes the frame's coordinate space.
The new observations await the oracle (see [SessionRequests](../NashiHost/SessionRequests.md)).

In the first app's recorded trees (`apps/clean-architecture-swiftui/recorded-trees.json`, taken with accessibility active) the scrolling large title of a pushed
screen has the header and static text traits (raw value 65600; steps `country`, `flag`, `close`). The root's large title, the large title of a sheet's root and every
inline title have the header trait alone (65536). The target adds static text to the scrolling title of a pushed list. The `navigation_title_accessibility_*`
goldens record no traits at all: accessibility is not active in the probe host.

## The bar over scrolled content

Public `scrolled_title_small_offsets`, `scrolled_title_switch_offsets`, `scrolled_title_far_offset`,
`scrolled_title_descending_offsets` and `scrolled_title_fine_offsets` scroll a large-title stack's list of 40 rows of 44 points
by `setContentOffset` to the resting offset (-168) plus d, and record both title labels at rest.

- Up to d = 48 the title is expanded: the offset stays as set, the large title stands at y 119.666667 - d with opacity 1, and the
  inline title stands at y 88.666667 with opacity 0.
- A set at d = 52 or more while expanded collapses the title and the offset ends 52 higher than set (`switch_offsets` 52 ends at
  104; `far_offset` 200 ends at 252). The large title's opacity is 0, and the inline one stands at y 73.666667 with opacity 1.
- While collapsed, a further set of 60 stays as set.
- A set of 44 or less while collapsed expands the title and the offset ends 52 lower than set (`switch_offsets` 0 ends at -52;
  `descending_offsets` 44 ends at -8). The next set, while expanded, stays as set.
- An offset above the resting one stays (`small_offsets` -20; the -52 after an expansion).

The target collapses and expands at the same 52 points, in a list that carries its screen's large title, and keeps an offset
above the top while the top inset is the one it was set against. A layout that moves the offset itself (content that fits, rows
removed, an estimate corrected) leaves the title collapsed exactly when the offset it ends at is 52 or more past rest. The probes' remaining differences are the x and width of the
title labels, from the replacement font.

The drawing is the target's own (ADR-0301): while the list's offset is past its top, a private view at the back of the bar paints
the list's ground color from the screen's top edge downward, full at the edge. Under a collapsed title it is 0.92 at 40 points
below the bar's top and nothing at 64 points below it. Under an expanded title it ends at the bar's top: the rows are below the
bar's upper part then, and the large title, which the goldens record at opacity 1, stays clear. `Tests/NashiBuildTests/SwiftUIScrolledBar.swift` holds the drawing and the offsets.

Not probed: where between d = 48 and 52 the title collapses, and between 44 and 60, while collapsed, it expands; the list's insets and the bar's
frame while collapsed (the target keeps the expanded ones), which `adjustedContentInset` and the bar's frame at d = 60 would
settle; an offset beyond the bottom, and an offset above the top in a list without a large title (the target clamps both); a collapsing
offset in a list whose content fits or that loses rows, which a set of 60 past rest on a list of 2 rows would settle.

## The shape behind a text button in the bar

`toolbar_long_button_drawing` draws the bar offscreen with and without `Button("Allow Push")`, over a grouped list and over the color
(0.82, 0.36, 0.11). The offscreen drawing shows the shape.

- The bar's views of the shape are 115.333333 by 44 at (270.666667, 62), with a corner radius of 22 on one of them; the content in it is
  4 points inside on every side.
- Over the grouped background (242, 242, 247) the shape's middle is (251, 251, 255) with a lighter rim about a point wide, and a soft shadow
  darkens the surroundings. Over the painted background its middle is (255, 220, 173), so the fill depends on what is behind it.

The text of the golden's button lies in the middle of the shape: its black pixels on the grouped background, in the row at y 84, run from
289.3 to 368.7 points, about the shape's middle 328.3.

The target gives the only toolbar item of a screen, when it is a `Button<Text>`, a capsule of the layout that is 14 points wider than the
text on each side and at least 44, so the text is in its middle and the capsule is 115.333333 wide for a text of 87.333333, ending 16 points
from the bar's edge. Another button alone has a capsule 10 points wider than its label on each side and at least 44, but for an image label 4
([below](#several-items-and-a-label-that-is-not-a-text)). Buttons that share a shape have 11 on each side
([Toolbars](Toolbars.md#oracle-answers)). A lone item whose label is a `Text` in a face of its own has 16 on each side
([Menus](Menus.md#oracle-answers), Q13).

The page of `sharedBackgroundVisibility(_:)` (https://developer.apple.com/documentation/swiftui/toolbarcontent/sharedbackgroundvisibility(_:),
read 2026-12-23) says that in contexts such as the iOS navigation bar toolbar items are given a glass background, shared by the items of one
logical group, and that hiding it puts an item in a group of its own. The target declares neither that modifier nor `ToolbarSpacer`, so a bar's
items are one group.

In the light appearance the target therefore fills one shape, 44 high, over the span of the capsules of all the shown items, with
(251, 251, 255), whatever an item holds: a button with a text, image, shape or stack label, a `NavigationLink`, or any other view. A private view
under the items carries the fill; the oracle's trees hold private views of that size. A `Button` keeps its padding behind view modifiers, a
modifier's body or a view of its own that holds nothing else; an item that is not a `Button` has its content 4 points inside, as before. An item
that is hidden, or has no content, is left out of the span and leaves the others their shape.
The target draws the shape's shadow and rim in a simple form ([below](#the-shadow-and-the-rim)). The dependence on the backdrop belongs to
the material and is not drawn (PROMPT.md §8, L5).

A probe of the shape around `A`, `toolbar_short_button_drawing`, was discarded after three oracle runs did not agree (ADR-0075).
`SwiftUI/SystemFont/toolbar_letter_button_layout` records the shape around `A` as 44 by 44 at (342, 62), with a corner radius of 22 on one
view and content 4 points inside, over a grouped list and over the color (0.13, 0.41, 0.77). At y 84 and x 348, 352, 354, 374, 376 and 380,
`toolbar_letter_button_grouped_fill` records (252, 252, 255) over the list and `toolbar_letter_button_painted_fill` records (186, 239, 255)
over the color. The target keeps its one fill, (251, 251, 255).

`SwiftUI/SystemFont/lone_narrow_button_points` records the bar's row at y 84 around the text `I`: (251, 251, 255) at x 344, 348, 354, 374,
380 and 384, inside a shape 44 wide that ends at 386, and (235, 235, 240) at x 340 and (236, 236, 241) at x 389, outside it, where the
material's shadow darkens the grouped background. The target gives all eight points.
`SwiftUI/SystemFont/lone_text_button_points` was discarded after three oracle runs did not agree and is asked again as
`SwiftUI/SystemFont/lone_text_button_resampled`, which records (251, 251, 255) at x 273, 277 and 383.666667 of the row at y 84,
(236, 236, 240) at x 268 and 388.666667, and black as the darkest pixel of the text's box. The target gives the background at x 273.
The long title's shape and text are also those of
`toolbar_long_button_drawing`, which does not build on the target because it makes its button from a title string.

A sheet's bar is the same bar: the first app's `flag` step ([trees](../../first-app-trees.md)) records the views of its `Close` item as 75 by
44 at (311, 78), with the content 67 by 36 inside them, and `SwiftUI/SystemFont/sheet_close_fill_settled` records the same frame, the fill
(251, 251, 255) 4 points inside each of its sides and darker pixels 5 points outside them. The target's rule above covers it. Its shape is
71.666667 wide at x 314.333333, 28 points wider than its text `Close` in the replacement font
([known gaps](../../known-gaps/SwiftUI/SystemFont.md#the-shapes-behind-the-bars-buttons)).

## The shadow and the rim

One shadow and one rim stand for every shape on a bar's material (ADR-0301): the shape behind the text buttons, the back button's
circle, and the search field and its close button, in the bars of screens and sheets. The values are read from the public golden
`SwiftUI/SystemFont/toolbar_long_button_drawing`, whose full rows and columns cross the shape of one button (115.333333 by 44 at
(270.666667, 62)) over the grouped background. Its probe does not build on the target. The red component lies this far under the
background's 242 (distance from the shape's edge in points):

| Side of the shape | Distances | Steps darker |
|---|---|---|
| Below (column x 304) | 0.5, 2, 5, 7, 10, 12 | 11, 10, 9, 8, 7, 6 |
| Beside (row y 84) | 2, 5, 9, 12, 16, 21, 31 | 7, 6, 5, 4, 3, 2, 1 |
| Above (column x 304) | 2, 4, 7, 11 | 5, 4, 3, 2 |

Around the narrow shape of one button with the text `I` (44 by 44 at (342, 62)), `SwiftUI/SystemFont/lone_narrow_button_surround` records:

| Side of the shape | Points | Steps darker |
|---|---|---|
| Above (x 364) | y 60, 56, 52 | 4, 3, 2 |
| Below (x 364) | y 108, 112, 118, 126, 136 | 10, 9, 6, 4, 1 |
| Beside (y 84) | x 338, 332, 324, 312 | 6, 4, 2, 1 |

`SwiftUI/SystemFont/lone_narrow_button_points` records 7 and 6 steps at x 340 and 389 of the same row. So the narrow shape darkens the
ground below it about as much as the wide one.

The target draws black at opacity 0.088, moved 7 points down and blurred by a Gaussian with a standard deviation of 16 points, the values
fitted to both shapes with equal weight (root mean square 0.9 step around the wide one, 0.7 around the narrow one). It passes both probes of
the narrow shape. The shadow reaches past the bar's edge, as the recorded columns do.

Just inside the edge the same rows and columns record (255, 255, 255) over 2/3 point and then (252, 252, 255); the target strokes a white
line 2/3 point wide there. In the dark style `SwiftUI/SystemFont/dark_navigation_bar_points` records (25, 25, 25) inside a text button's shape, black above it
and (50, 50, 50) at its top edge; the target fills the shape so and strokes the line in white at alpha 0.11. The shadow is not observed
over black.

## The shape behind the back button

The first app's `country` step records the views of the back button without a text as 44 by 44 at (16, 62), with a corner radius of 22, and
its mark's image view as 16.333333 by 23 at (29.666667, 72.666667). `SwiftUI/SystemFont/return_circle_fill_points` records (251, 251, 255) at
four points inside the circle and darker pixels at a corner of its box and beside it. The target fills that circle with
the fill of the text button's shape, as a layer, on every bar that shows such a button, SwiftUI's or UIKit's, with its
[shadow and rim](#the-shadow-and-the-rim). The dependence on the backdrop belongs to the material and is not drawn (PROMPT.md §8, L5). No shape is drawn beside a back title, which no
observation records.

`SwiftUI/SystemFont/return_mark_dark_standing` records the darkest point of the mark's box as (25, 25, 29), and `return_mark_ink_tinted`
records (25, 25, 28) with a tint on the stack, under which the image view's `tintColor` is that tint. The target's mark is the icon that the
table of `Sources/UIKit/SystemIcons` gives `chevron.backward`, from Material Symbols (PROMPT.md §2.2 item 10), as large as the image view
allows. In the light style it paints it (25, 25, 29), whatever the tint. In the dark style `dark_back_button_points` records (244, 243, 244) as the brightest point of the mark and
(25, 25, 25) inside the circle; the target paints both for a SwiftUI stack. Not verified against the oracle: the dark mark and circle
under `tint(.red)` on the stack. Not probed: the mark of UIKit's own bar in the dark style, where the target paints
the tint, and under `UINavigationBar.tintColor` in either style; the darkest or lightest point of the mark's box would settle it.

### Several items, and a label that is not a `Text`

`paired_text_capsule_points` records one shape, 112 by 44 at (274, 62), around the two buttons `Edit` and `Add`, and
`swatch_label_capsule_points` one of 50 by 44 at (336, 62) around a button whose label is a colored rectangle 30 wide. Both fill it at
(251, 251, 255) or (252, 252, 255). The rule above gives 50 for the swatch. For the two buttons, each 11 points inside its cell in the shared shape
([Toolbars](Toolbars.md#oracle-answers)), it gives the recorded shape.

Three probes ask the simulator what these two goldens leave open, and all three are quarantined: three oracle runs did not agree. No golden
holds a value of theirs. The table is historical and unverified: it is what a golden of the first form of `drawn_label_capsule_points` held
(`source_sha256` d2950319d0d940b85d6fecac535a729e488b719f55b6e5f2bb4e6b979086c5a2), which made its image's rendering mode with
`Image.renderingMode(_:)`, before the quarantine of the repaired probe removed it. One button each:

| Label | Shape | Label frame |
|---|---|---|
| Image 30 by 20 | 44 by 44 at (342, 62) | 30 by 20 at (349, 74) |
| `Path` rectangle 40 wide | 60 by 44 at (326, 62) | 40 by 20 at (336, 74) |
| `Path` rectangle 100 wide | 120 by 44 at (266, 62) | 100 by 20 at (276, 74) |
| `HStack` of a text and a rectangle 20 wide | 70 by 44 at (316, 62) | 50 by 20.333333 at (326, 73.833333) |

By these values a drawn label has 10 points on each side, and an image 30 wide has a shape 44 wide, narrower than that rule's 50. The target pads
an image label by 4, the content view's inset, to at least 44. That padding is not verified.

`nonbutton_item_capsule_points` (a `NavigationLink`, a `Text`, a colored rectangle, and a button beside a rectangle) and
`several_item_capsule_points` (two and three buttons with other titles) have no recording at all. Which records varied in the three is not known.
The second was discarded on 2026-12-23: a later run agreed, which gives a quarantined probe no golden.

### Not probed

- A back button that shows a title.
- The shape around a button behind modifiers or a view of its own, and around a hidden button: the bar's views with `Done` under
  `disabled(true)`, under `padding()` and under `hidden()` beside a second button would settle them.
- The font and width of a bar button's text, and the 14 points on each side of it: the global frames of the label's text and of the shape for
  `Text` labels `Close`, `Allow Push` and `Done` as the only item, on a root screen and in a sheet, beside the widths of those texts at
  regular, medium and semibold weight would settle them.
- The shape around items of one `ToolbarItemGroup`: its frame and the labels' would settle it.
