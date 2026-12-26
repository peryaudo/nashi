<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Layout

The behavior this area covers is in [the memo](../../spec/SwiftUI/Layout.md). The following is not covered. Unless marked "declared", the name has no
declaration on the target. "Declared" here means that it traps when used.

## Left out by the item's goal

- Grids: `Grid`, `GridRow`, `LazyVGrid`, `LazyHGrid`, `GridItem`, and the grid modifiers. Also the lazy stacks.
- Custom layouts: `Layout`, `AnyLayout`, `VStackLayout`, `HStackLayout`, `ZStackLayout`, `ViewThatFits`, `ProposedViewSize`, `ViewSpacing`, `LayoutSubview`,
  `LayoutValueKey`.
- Alignment guides: `View.alignmentGuide(_:computeValue:)`, `AlignmentID`, `ViewDimensions`, `HorizontalAlignment.init(_:)`, `VerticalAlignment.init(_:)` and
  `combineExplicit(_:)`. How an explicit guide passes through nested stacks is therefore open too.
- Layout priority: `View.layoutPriority(_:)`.
- Text baselines: `VerticalAlignment.firstTextBaseline` and `lastTextBaseline` and the six `Alignment` members for them. They need text.

## Not named by the goal

- `Divider`. Its entry is in this area because the area owns the type; its behavior is in [FormControls](../../spec/SwiftUI/FormControls.md).
- The forms of `overlay` and `background` are in [OverlaysAndBackgrounds](OverlaysAndBackgrounds.md).
- `position`,
  `safeAreaInset`, `safeAreaPadding`, `edgesIgnoringSafeArea(_:)`, `containerRelativeFrame`.
- The safe area of the keyboard while a keyboard is on screen.
- The drawn pixels of `Rectangle` and of a background: the area judges frames.

## Beyond the bound of the item

These get at most the probes that the first review round holds, and those may fail on the target with their goldens unchanged. None is recorded yet.

- Feedback that does not come to rest: a size written to state that changes the same size.
- Non-finite and degenerate input: NaN or infinity as padding, spacing, width or ratio; a ratio of zero or below; a minimum above the maximum; a negative width or height.

## Members of this area's types without an entry

Read against the types' pages on 2026-12-20. The entries of these types are under `SwiftUI/<Type>`, which is not a target area, with `membersTranscribed` false on the type. What is
missing stays so until the type's own area is queued:

- `Alignment`: the six members for text baselines.
- `HorizontalAlignment`: `listRowSeparatorLeading`, `listRowSeparatorTrailing`, `init(_:)`, `combineExplicit(_:)`.
- `VerticalAlignment`: `firstTextBaseline`, `lastTextBaseline`, `init(_:)`, `combineExplicit(_:)`.
- `Edge`: `init(_:)` from an `Edge3D`, and `Edge.Corner`. `Edge.Set` has all its members.
- `EdgeInsets`: `init(_:)` from UIKit's directional insets, and `inset(by:edges:)`.
- `Rectangle`: the conformance to `RoundedRectangularShape` (iOS 26.0) and what it requires.

`ZStack.init(alignment:spacing:content:)` and `ZStackContent3D` are for visionOS alone, so the target does not need them.

`Rectangle.body` gives `EmptyView` on the target in place of `_ShapeView`, which has no page
([WitnessInventory](WitnessInventory.md)).

## The inside of a focused text field

`tools/app-scenario --source-directory Tests/SqueezedStacksApp` passes `launch` and fails `focus` and `dismiss`: below the `UITextField` the recording has UIKit's
private views of the caret and the selection, six of them plain `UIView`s, and the target makes none. The frames and accessibility entries of the app's views
agree at all three steps (`Tests/NashiBuildTests/test_squeezed_stacks_app.py`). It is not a matter of how a stack shares its length.

## Stacks larger than their proposal, and rounding of UIKit views

Open, not verified against the oracle. Both rules of
[the launch-tree section of the memo](../../spec/SwiftUI/Layout.md#recorded-by-the-first-apps-launch-tree) rest on the first app's
recorded tree. The work that added them may add no probe (PROMPT.md, "Bound of the review").

- A rigid child that makes a `VStack` or `HStack` larger than its proposal across the axis: the frames of a flexible sibling, for
  example with a 90-point-wide child and a color in a `VStack` in `frame(width: 40)`, and the same in height for an `HStack`.
- The same overflow along the axis with two flexible children. `vstack_overflow` and `hstack_overflow` have one.
- The same cases for a `ZStack`.
- The window frames of a `UISwitch`, a `UISegmentedControl`, a `UISlider` and the view of a `UIViewRepresentable` that SwiftUI places
  with an origin and a size on half pixels, in x and in y. The tree shows a half-pixel x for switches only.

## Resolved compilation repairs

The initial local layout judge reported 81/154 PASS and 73 FAIL, all Linux compile errors. The affected probes have since been repaired by constructing the colors with `Color(UIColor.blue)` or `Color(UIColor.green)` and giving the mixed ratio arrays an explicit `[CGFloat]` type. The fresh oracle recordings are in place. The current public Layout judge reports 157/157 PASS, including the repaired `overlay_group_modifiers` probe.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/SwiftUI.swift`:1286: View.fixedSize() and fixedSize(horizontal:vertical:) on views other than a resizable symbol, such as Text, stacks and flexible frames, in a narrow proposal.
- Review finding open, not verified against the oracle: `docs/spec/SwiftUI/Layout.md`:331: How a VStack or HStack short of room orders two views of equal flexibility whose smallest answers differ, and what it offers when a view served later has a smallest answer larger than its share (for example a text, a fixed view and a flexible view at lengths between the sums of their smallest and ideal lengths).
