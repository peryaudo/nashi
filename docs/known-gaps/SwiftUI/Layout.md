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
- `View.overlay(alignment:content:)`. See [Appearance](Appearance.md) for overlay and offset.
- `View.fixedSize()` and `fixedSize(horizontal:vertical:)`, `position`, `scaledToFit()`, `scaledToFill()`, `aspectRatio(_:contentMode:)` for a `CGSize`,
  `safeAreaInset`, `safeAreaPadding`, `edgesIgnoringSafeArea(_:)`, `containerRelativeFrame`, `background(_:in:fillStyle:)`.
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

## Compilation repairs awaiting verification

The initial local layout judge reported 81/154 PASS and 73 FAIL, all Linux compile errors. The affected probes have since been repaired by constructing the colors with `Color(UIColor.blue)` or `Color(UIColor.green)` and giving the mixed ratio arrays an explicit `[CGFloat]` type. Fresh oracle recordings and target verification are pending. These are layout probes of ordinary cases.

### Group modifier overlay probe setup

`overlay_group_modifiers` records per-member frames, spacing and background frames
on both explicit axes, as described in the memo. The target's public judge reports
that the probe cannot compile because `overlay(alignment:content:)` is unavailable.
The target has `overlay(_:alignment:)`, which can take the resulting conditional
View from a separate ViewBuilder. The probe is unchanged and the layout unit tests
exercise the available entry point.
