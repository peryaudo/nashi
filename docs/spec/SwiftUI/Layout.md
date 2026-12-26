<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Layout

Spec memo for how SwiftUI sizes and places views: `VStack`, `HStack` and `ZStack`, `Spacer`, `padding`, `frame`, `background`, `hidden`, `Rectangle`,
`aspectRatio`, `ignoresSafeArea`, and `GeometryReader` among them. How the tree is evaluated, how the hosting controller sizes its root, and what it does
with a root of several views is in [ViewCore](ViewCore.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/Layout.md).

The oracle has recorded public goldens for this area. "Documented behavior" summarizes the cited pages and talks. The observations below cite the public probes.

## Scope

What must match is the global frame of every child, and the `body` counts after each step, for views whose updates come to rest and for ordinary sizes.
Feedback that does not come to rest, and non-finite or degenerate input (a minimum above a maximum, a ratio of zero or below), are outside the bound; the gaps
file holds them. The set of probes closes after the second review round.

## Sources

Fetched 2026-12-20, one page at a time. S stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [VS] [HS] [ZS] | S/vstack, S/hstack, S/zstack, with the page of each initializer |
| [Spacer] [minLength] | S/spacer, S/spacer/init(minlength:), S/spacer/minlength |
| [Divider] [Rect] | S/divider, S/rectangle |
| [Al] [HA] [VA] | S/alignment, S/horizontalalignment, S/verticalalignment, with the member pages that the entries cite |
| [Edge] [Set] [EI] | S/edge, S/edge/set, S/edgeinsets, with the member pages |
| [CM] [SAR] | S/contentmode, S/safearearegions, with the member pages |
| [pad] [pad.len] [pad.ins] | S/view/padding(_:_:), S/view/padding(_:)-68shk, S/view/padding(_:) |
| [frame] [flex] | S/view/frame(width:height:alignment:), S/view/frame(minwidth:idealwidth:maxwidth:minheight:idealheight:maxheight:alignment:) |
| [bg] [bg.content] [bg.style] | S/view/background(_:alignment:), S/view/background(alignment:content:), S/view/background(_:ignoressafeareaedges:) |
| [overlay] [hidden] | S/view/overlay(_:alignment:), S/view/hidden() |
| [ratio] [safe] | S/view/aspectratio(_:contentmode:), S/view/ignoressafearea(_:edges:) |
| [GR] [GP] | S/geometryreader, S/geometryproxy |
| [PVS] [spacing] | S/proposedviewsize, S/layoutsubview/spacing |
| [simple] [addbg] | S/laying-out-a-simple-view, S/adding-a-background-to-your-view |
| [W237] | https://developer.apple.com/videos/play/wwdc2019/237/ (transcript, "Building Custom Views with SwiftUI") |
| [W10056] | https://developer.apple.com/videos/play/wwdc2022/10056/ (transcript, "Compose custom layouts with SwiftUI") |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2): they write `ContentBuilder` for `ViewBuilder`, and mark
`background(_:alignment:)` and `overlay(_:alignment:)` deprecated from 27.3. [safe] refers to a form `ignoresSafeArea(_:alignment:)`, whose page gave 404.

## Documented behavior

### Proposal and answer

- D1. Layout goes down and up the tree. A parent proposes a size to a child, the child chooses its own size, and the parent places the child. The parent
  cannot force a size [W237] [simple].
- D2. The corners of a view are rounded to the nearest pixel [W237].
- D3. A dimension of a proposal may be absent. Asked with zero a view answers with its minimum, with infinity its maximum, with nothing its ideal size
  [PVS]. One dimension can be asked so while the other is fixed [PVS].
- D4. Colors and shapes take all the space offered [simple] [frame]. Others have an ideal size of their own [simple].
- D5. The root view is centered in the space of its host [W237].

### Stacks

- D6. `VStack` and `HStack` place their children in order along an axis, without overlap. Alignment defaults to the center; spacing defaults to nil, which lets the stack choose a
  distance for each pair of neighbors [VS] [HS]. The choice comes from preferences that each view has for its edges and may depend on both neighbors
  [spacing] [W10056]. A given spacing replaces the preferences [W10056].
- D7. A stack first takes its spacing off the proposal. The rest is divided equally among the children without a size; the least flexible child gets the first offer and
  its answer is taken off. This repeats until all have a size [W237].
- D8. The children are then lined up with the spacing and aligned on the other axis, and the stack takes the size that just encloses them [W237].
- D9. `ZStack` puts later children in front of earlier ones and aligns them in both axes, by default at their centers [ZS]. Its size is that of its largest child
  [simple]; the sizes of its children do not depend on one another [addbg].

### Spacer

- D10. A spacer has no content and expands as far as it can along the axis of its stack. A stack that contains one takes the space its parent allows on that axis;
  without one, the stack goes up to the sum of its children's ideal sizes [Spacer].
- D11. With `minLength` nil the system's default spacing between views applies [minLength].

### Padding

- D12. Padding proposes to its child the proposal less the insets, answers with the child's size plus the insets, and places the child by them [W237] [simple].
- D13. `padding(_:_:)` pads the given edges, all by default, by the given length. For nil the amount is chosen for platform and context [pad]; the talk names
  the platform, the type size and the environment [W237]. `padding(_:)` takes one length for all edges [pad.len], or one per edge [pad.ins].
- D14. Modifiers apply in the order written: a background after padding covers the padding, before it does not [pad].

### Frame

- D15. `frame(width:height:alignment:)` has the given size in each dimension that is not nil, and takes the child's sizing in the other. The child is placed by
  the alignment and may be larger than the frame and reach beyond it [frame].
- D16. The flexible form proposes to its child its own proposal, clamped to the constraints, with the ideal value where the proposal has none [flex].
- D17. Its size in a dimension with neither minimum nor maximum is the child's. With both it is the proposal clamped to them. With one it is the proposal
  clamped to that one if there is only a minimum and the proposal is less than the child, or only a maximum and the proposal is greater than the child; else the
  child's size [flex].
- D18. Every characteristic nil is not a valid use [flex].

### Background, overlay, hidden

- D19. A background is proposed the size of the view it belongs to and does not change that view's size [addbg] [W237]. Several views in the closure form an implicit
  `ZStack` with center alignment; the alignment given places that stack as one unit [bg.content].
- D20. A style as background fills the view's bounds, and ignores the safe area at the given edges, all by default [bg.style].
- D21. An overlay is the same in front: the modified view alone decides the layout [overlay].
- D22. A hidden view is not drawn and gets no events, but stays in the hierarchy and keeps its place [hidden].

### Aspect ratio

- D23. The ratio is width over height. Nil keeps the view's own. `.fit` and `.fill` say whether the result fits in the space of the parent or fills it [ratio].

### Safe area and geometry

- D24. Views are sized and placed inside the safe area by default. `ignoresSafeArea` proposes the size enlarged at the given edges and regions, by default all [safe]. Edges not
  named stay as they are. The keyboard's safe area is a region of its own [SAR] [addbg].
- D25. For a view of fixed size the enlarged space may move it: the alignment then follows from the ignored edges, so that ignoring only the bottom aligns at the
  bottom [safe]. This page describes a later SDK.
- D26. `GeometryReader` offers its parent a flexible size [GR].

### Direction

- D27. Leading is left and trailing right in a left-to-right environment, and reversed in a right-to-left one [Al].

## Recorded by earlier areas

The window of these probes is 402 x 874 points with a safe area from y 62 to y 840.

- `SwiftUI/ViewCore/range_frames`: three flexible views at the root stand under one another, 254 points high at y 62, 324 and 586, so 8 points apart.
- `SwiftUI/ViewCore/hosting_size_color_unbounded_width` and `..._height`: a color takes 10 points in a dimension without bound.
- `SwiftUI/ViewCore/hosting_size_foreach_fractional` and `hosting_size_nested_group_fractional`: the fitted size is rounded up to the pixel.
- `SwiftUI/ViewCore/geometry_content_two`, `geometry_content_three`, `geometry_content_group`: several flexible views in a `GeometryReader` lie over one another in its
  full rectangle.
- `SwiftUI/ViewCore/two_colors`: colors make no UIKit view below the hosting view.
- `SwiftUI/ViewCore/geometry_offset_resize`: the global frame is relative to the window.

That the implicit stack at the root equals a `VStack` written out is not recorded: see S1.

## Declarations

- `EdgeInsets`, `Edge.Set` and the alignments lacked members that a probe of this area needs. Added with entries: the five missing combinations at top and bottom,
  `horizontal`, `vertical` and the initializer of `Alignment`; `HorizontalAlignment.trailing`; `VerticalAlignment.top` and `bottom`; `Edge.Set.vertical` and
  `init(_:)`; the four insets and the initializer of `EdgeInsets`; `Spacer.minLength`; `SafeAreaRegions.container` and `keyboard`; and
  `View.padding(_:)` for insets. These entries now link to compile probes in this area. Their compile probes have oracle goldens.
- The alignment and safe-area static members are stored constants.
- The pages show no `body` for the stacks, `Spacer` and `Divider`; their witness is `Never` ([WitnessInventory](WitnessInventory.md)).
- `background(_:alignment:)` is marked as disfavored on the target because the pinned compiler takes the style overload (background_overload) for a Color. The two differ at the edge of the safe area (D19, D20).

### Which area the entries are under

Six types that this area uses are not transcribed whole: `Alignment`, `HorizontalAlignment`, `VerticalAlignment`, `Edge` with `Edge.Set`, `EdgeInsets` and
`Rectangle`. Their entries (type, conformances, members) are under `SwiftUI/<Type>`, which is not a target area, with `membersTranscribed` false on the type; the modifiers are under
`SwiftUI/View`, as before ([DECISIONS.md](../../../DECISIONS.md), 2026-12-20). `SwiftUI/Layout` owns `VStack`, `HStack`, `ZStack`, `Spacer`, `Divider`, `ContentMode` and
`SafeAreaRegions`, each whole for iOS: the second initializer of `ZStack` is for visionOS alone.

## How to observe

- Mount the view in a hosting controller in a window, as the probes of ViewCore do. Record after each step the snapshot, the frames, and the `body` counts.
- A frame is taken by a `GeometryReader` with `Color.clear` and `preference(key:value:)` in the background of the view measured. This uses the background under test: for
  D19 itself, take the frame also with the `GeometryReader` as the child, and compare.
- The parent's proposal shows as the frame of a flexible child. An unbounded or absent proposal comes from `sizeThatFits(in:)` of the hosting controller
  with a very large value, or from a parent that has an ideal size.
- Give children different fixed sizes, so that a swapped alignment or order shows.
- Make the numbers such that rounding shows: the pixel is a third of a point. Compare frames in global coordinates and sizes from the proxy; only one of them may be rounded.
- Leaves are `Color` and `Rectangle`. The `squeezed_*` probes (S14) also use `Text` in Liberation Sans, a generated `Image`, a `TextField` and a `Button`.

## Questions and corresponding oracle observations

### Values

The value sets below are not generated by a rule in any page, so each is to be recorded whole.

- A1. `rawValue` of the four cases of `Edge` and the order of `allCases`; `Edge(rawValue:)` just outside the range.
- A2. `rawValue` of the seven static members of `Edge.Set`; whether `init(_:)` of each edge equals the static member of that name, and `horizontal`, `vertical` and `all` the
  unions. `contains` and `union` as `OptionSet` gives them.
- A3. `rawValue` of `SafeAreaRegions.container`, `keyboard` and `all`: whether `all` holds only these two bits or every bit.
- A4. `EdgeInsets()`: four zeros or something else. Equality when one inset differs.
- A5. Whether each of the nine alignments equals `Alignment(horizontal:vertical:)` of its parts, and what `horizontal` and `vertical` read.
- A6. `ContentMode.allCases` and its order. `Spacer().minLength`: nil or a number.

### Stacks

- S1. Default spacing in `VStack` and `HStack` for each pair of color, rectangle, nested stack, padded view, framed view, hidden view, `GeometryReader`, `ZStack` and
  `Spacer`. One constant for all pairs, or a value that depends on the pair, above all beside a `Spacer` or a nested stack whose own edge is a `Spacer`.
- S2. Whether `EmptyView`, a false `if` and an empty `ForEach` in a stack take spacing. (At the root they take none, ViewCore S3.)
- S3. Spacing of 0, a fraction, and a negative value.
- S4. Dividing the space: three flexible children; one fixed and two flexible; children with different maximum and minimum widths, in an order in which the least
  flexible is not first. The frames tell whether D7 holds and what breaks a tie. Candidates for "least flexible": the smallest range between minimum and maximum, or the
  smallest maximum.
- S5. Fixed children whose sum exceeds the stack's space: does the stack exceed its parent, and where is it placed. What does a flexible child beside them get: zero or more.
- S6. The stack's size on the other axis with a flexible child, with fixed children only, and with one of each.
- S7. The three horizontal alignments in a `VStack` and the three vertical ones in an `HStack`, with children of different fixed sizes.
- S8. Thirds and sevenths: whether the positions of the children are rounded each from the exact sum, or added up from rounded sizes. Frames for widths that are no whole
  number of pixels, and a centered child whose offset falls on half a pixel.
- S9. A stack of no child, and of one child: size and place.
- S10. Nested stacks, two levels, of mixed axes with spacers, as the rows of the first app are.
- S11. `ZStack`: the size with one flexible and one fixed child and with two fixed children of which one is wider and one taller; the nine alignments.
- S12. Whether `layoutDirection` set to right to left reverses the order of an `HStack`, the leading edge of padding, and leading alignment in `VStack`, `ZStack` and `frame`,
  and whether global frames show it.
- S13. Children through `Group`, `ForEach`, an optional and an `if`, compared with the same children written directly.

- S14. A column short of room (D7 and S4 leave open in what order and with what size the children get their offers when spacers, a picture of fixed proportions, a padded
  nested stack and texts share it). The `squeezed_stack_height_*` probes use five heights, and `..._360` also 220, below the sum of the minimums, `squeezed_stack_without_picture`, `..._without_spacers` and
  `..._color_picture` vary the children at 477, `squeezed_card_height_115` and `..._90` take the card's column alone, `squeezed_row_picture_and_text` takes the row,
  and `squeezed_text_below_lines` offers a two-line text less than its lines. They record frames only, in Liberation Sans. Answered under "How a stack shares a length
  that is short", except the height of 220.

### Spacer

- P1. The length along the axis when the stack is squeezed, for `minLength` nil, 0 and 30: whether nil gives 8, another length or 0, and whether default spacing is
  added on both sides of it.
- P2. Its size on the other axis: zero or the stack's.
- P3. Two and three spacers in one stack, with equal and with different minimum lengths; a spacer beside a flexible color: equal shares or one of them first.
- P4. A spacer in a `ZStack`, as the root, in a `background`, and inside a `Group` in an `HStack`: does it expand on both axes, on one, or not at all.
- P5. A stack with a spacer asked for its size without a bound: the spacer at its minimum or at another ideal length.

### Padding

- Q1. The default amount, on all edges, `.horizontal`, `.vertical` and each single edge. Whether it differs in a window of another width.
- Q2. Padding of more than the space offered: the child's size (zero or negative) and the padded view's.
- Q3. Zero, a fraction, and a negative length. A negative one may enlarge the child, or be taken as zero.
- Q4. An `EdgeInsets` with four different values, and two paddings one after the other compared with their sum.
- Q5. Padding beside siblings: whether it changes the default spacing at its padded edges.

### Frame

- F1. Fixed width alone, height alone, both, for a flexible and for a fixed child; the nine alignments for a child smaller than the frame.
- F2. A fixed child larger than the frame: by how much it overhangs at each alignment, and what its neighbors in a stack do.
- F3. `maxWidth: .infinity` alone, with a height, and with each alignment, around a fixed child: in a stack, at the root, and beside a second such view (equal halves
  less the spacing, or not).
- F4. D17 for every combination of minimum, ideal and maximum on one axis, with a proposal below the minimum, between, and above the maximum, for a child that is fixed
  and one that is flexible. The page leaves open what "size of this view" is where the child answers a clamped proposal.
- F5. `idealWidth` and `idealHeight` under an absent proposal and under a given one.
- F6. A frame around a frame, a padding around a frame and a frame around padding.
- F7. `frame()` with no argument in either form: as if it were not there, or not.

### Background and hidden

- G1. A background of fixed size larger than its view, and smaller, at the nine alignments. The view's own frame and its neighbors' must not change.
- G2. A background of two views: the frames against D19, with center and leading alignment.
- G3. Whether a preference set in a background reaches the parent, and in which order `reduce` sees the view's value and the background's.
- G4. Which overload `background(Color.red)` takes: compare `type(of:)` of it with that of `background(Color.red, ignoresSafeAreaEdges: .all)`, without recording a
  type's name.
- G5. Evaluations of a view with its own `body` in the background when only the foreground's input changes, and the reverse.
- G6. A hidden view's frame and its neighbors', whether its preferences reach the parent, whether it keeps state when the state changes, and whether the snapshot differs.

### Rectangle and aspect ratio

- R1. `Rectangle` at the root, in a stack and without a bound: the size offered, and 10 points as a color has, or not. Whether it makes a UIKit view below the hosting view.
- R2. `aspectRatio` with 2, 0.5 and 4/3, both modes, around a flexible view, in a wide and in a tall space: size of the view, and the size the parent sees under `.fill`,
  where the view is larger than its space.
- R3. The ratio nil: around a flexible view, a view with an ideal width and height, and a fixed one.
- R4. `aspectRatio` around a fixed view: is the view's size kept, and is the result the fitted size or the view's.
- R5. `aspectRatio` in an `HStack` beside a flexible view, and when one or both dimensions have no bound.
- R6. Rounding of a fitted size that is no whole number of pixels.

### Safe area

- T1. `ignoresSafeArea()` on the root, for a flexible view and for a fixed one. The fixed view may stay centered in the safe area, or move to the center of the window.
  Answered in part (`ignored_safe_area_low_window`, frames as high as their window, top inset 62 at every height): at 62, 64, 70 and 90 the frame is at
  y = 0, at 48 and 60 at y = height - 62, and at 20 and 36, where it rests wholly below the window, it stays centered on the empty safe area, y = 62 - height / 2.
  `SwiftUI/TextContents/attributed_line_patterns` and `sum_wrapping` show y = 0 at 96 and 192. Other content in a window lower than 62 is not probed.
- T2. Only `.top`, only `.bottom`, `.horizontal`: the frame of a flexible and of a fixed view (D25 is written for a later SDK).
- T3. On one child of a `VStack` that touches the safe area's edge, and on one that does not: which children grow, and whether their siblings move. On a child inside padding, so that it lies
  10 points from the edge.
- T4. On a view whose fixed frame is applied outside of it, and inside of it.
- T5. `.container`, `.keyboard` and the empty set as regions without a keyboard on screen.
- T6. In a `background`: how far the background reaches, and whether the view in front moves.
- T7. The size a `GeometryReader` sees inside and outside of `ignoresSafeArea()`.

### GeometryReader

- Z1. A `GeometryReader` among siblings in a stack: the share it gets, and its size when nothing bounds it.
- Z2. The place of one fixed child smaller than the reader: top leading, or center.
- Z3. `.local` and `.global` frames of a child inside padding and nested stacks.

### Updates

- U1. `body` counts and frames after a change of state that alters the spacing, the alignment, the padding, the frame, and the aspect ratio. The owner is expected once for each; whether
  a child with unchanged input and its own `body` is evaluated, and how often the closure of a `GeometryReader` runs when its size does and does not change.
- U2. A child inserted and removed in a stack with default spacing; frames and counts after each step.
- U3. The same view after the window's size changes: frames, and whether any `body` runs.

## Probe coverage

Public sources now exercise the declaration additions, the entire value domains in A1–A6, and mounted layout. The spacing matrix uses independently bounded pairs of concrete views in both axes, including nested stacks with spacers at an edge. Other stack probes exercise explicit spacing, empty and grouped children, cross-axis alignment, flexible shares, overflow and fractional positions. Spacer probes cover squeezed, equal and unequal shares, grouping, layering and fitting proposals.

Padding probes vary edges, lengths, insets, composition and proposal size. Fixed and flexible frame probes vary alignment, constraints and proposals, including all seven nonempty combinations of minimum, ideal and maximum on the horizontal axis. Background probes measure the foreground and background separately, including a geometry-reader foreground, and record preference order and overload type equality. Hidden views, aspect ratios, safe-area edges and regions, and geometry coordinates have corresponding mounted probes. State-driven probes record successive counts and frames for spacing, alignment, padding, fixed size, aspect ratio, geometry closures, conditional children, foreground/background inputs and hidden child state. The resize probe also records the host snapshot and counts.

The holdout samples the public mounted behaviors with other inputs, including default and explicit stack spacing, alignment, empty children, flexible shares, spacers, padding, fixed and maximum frames, backgrounds, hidden children, aspect ratios, safe area, geometry placement and state-driven changes. Sources are under the area's protected holdout directory. The `squeezed_*` probes (S14) are public only, and the holdout does not cover them: the item's goal counts 12 public probes and its probe set is closed.

The initial oracle run is summarized below. The repaired Color and aspect-ratio probes and the two follow-up spacer probes await fresh oracle observations. The flexible frame with every argument nil is described as invalid in D18; it is outside ordinary use and has no runtime probe. The gaps file records the other points left out by the goal.

## Recorded by this area

Names below are public probes in SwiftUI/Layout.

- A1–A3: edge_values records raw values 0 through 3 in declaration order, edge_set_values records the four individual bits and their unions, and safe_area_values records container 1, keyboard 2, all UInt.max.
- A6: content_mode_cases records fit then fill.
- S1–S4: vstack_default_spacing has gaps of 8; hstack_spacing_after_spacer records no gap beside the spacer. hstack_spacing_after_nested and vstack_spacing_after_nested record no gap adjacent to the trailing spacer of a same-axis nested stack. The nested stack retains its ordinary share of the offered size. hstack_flexible_shares records three equal shares after subtracting spacing. S8: hstack_fractional_children records exact fractional geometry, contrary to applying pixel rounding to the recorded proxy frames.
- P1–P5: spacer_cross_axis records zero cross-axis size, spacer_root fills both axes, spacer_equal_shares records equal shares between two spacers with fixed content, and spacer_unbounded records a fitted width of 72 for fixed widths 21 and 43. spacer_shares records the three spacers at their minima beside a flexible color.
- Q1: padding_default_edges records 16 points on each selected edge.
- F4: frame_min_fixed records the minimum width of 45 at offers of 30, 60 and 100; frame_min_flexible records widths of 45, 60 and 100. frame_max_fixed records widths of 30, 60 and 75 at these offers, for maximum 75.
- G3: background_preference_order records back before front. G4: background_overload records equality with the style overload and inequality with the explicit view overload. G6: hidden_siblings records the hidden child's original size and preferences.
- T7: safe_area_geometry_comparison records a reader outside the modifier at 402 by 778 and the extended child at 402 by 874.
- Z2: geometry_fixed_child records the fixed child at the reader's top leading corner.

- A4–A5: edge_insets_values and alignment_values record the zero initializer, equality of insets, and the combinations of horizontal and vertical alignments. spacer_min_length records nil, zero and the explicit minimum.
- S5–S7: the overflow and alignment probes record that fixed child dimensions are retained even when the sum exceeds the proposal, with cross-axis alignment supplied by the stack.
- P4: spacer_layered and spacer_background record the background or layered spacer at the fixed foreground's size.
- Q2–Q5: padding_exceeds_offer, padding_lengths, padding_insets, padding_composition and padding_sibling_spacing record the child's proposal after subtracting insets, including zero and negative lengths, and the outer size.
- F1–F3 and F6–F7: frame_fixed_alignments, frame_overflow_alignments, frame_maximum_alignment, frame_nested, frame_padding_order, frame_no_arguments record the fixed frame's size and the aligned child's size, including overflow.
- F5: frame_ideal_unbounded records the specified ideal dimensions where both bounds are absent; frame_ideal_fixed and frame_ideal_flexible show ideal dimensions do not override ordinary offers.
- R1–R6: rectangle_root, rectangle_in_stack, aspect_fit_wide, aspect_fill_wide, aspect_nil_ideal, aspect_fixed_child, aspect_stack, aspect_unbounded_both and aspect_unbounded_height record shape expansion, the aspect-adjusted proposals, and the unchanged size of a fixed child. With both bounds absent, aspect_unbounded_both records the ideal 10 by 10 content size plus the safe-area insets.
- T1–T5: safe_area_edges, safe_area_fixed_edges, safe_area_stack_edge, safe_area_padding, safe_area_frame_inside, safe_area_frame_outside, safe_area_regions record extension only at contacted safe edges and fixed views remaining centered at their original size. D25 does not describe the recorded fixed-size behavior.
- U: update_spacing, update_alignment and update_padding record an initial refresh of the body of a child containing a frame on its first changed input revision. update_frame and update_aspect_ratio record no initial refresh for a plain Rectangle child.

## How a stack shares a length that is short

The `squeezed_*` probes (S14) agree with D7 in this form, which the target follows:

1. The spacing is taken off the length offered.
2. The views that are no spacers are served first, the least flexible first. Flexibility is the answer to an unbounded length less the answer to a length of zero.
3. Each in turn is offered what is left, less the minimum lengths of the spacers, divided by the number of these views still to be served. What it does not take is
   left for those after it. A view already served is not offered it again.
4. The spacers share what is left.
5. A text offered less than its lines answers with the lines that fit, and with one line when not even one fits. A nested stack shares its offer by these same
   rules, and when its views cannot shrink that far it answers with more than the offer.

So a text can be cut while spacers of the outer stack still have length. In `squeezed_stack_height_477` the padded card, whose answers differ by one line of its
message (201.333333 to 221.333333 points), is served before the picture (0 to 120). It is 201.333333 high with the message on one line, the picture is 120 high, and
the two spacers hold 95.666667 points between them. A comparison by the largest answer in place of step 2 would serve the picture first and leave the card whole, so
the recording rules it out. The same holds at 440, and at 360 the card stays 201.333333 and the picture shrinks to 98.666667. At 520 and 778, and without the
picture or the spacers at 477, the message keeps two lines. A color of ratio 2 gets the same frames as the image (`squeezed_stack_color_picture`).

`squeezed_card_height_115` and `..._90` both record the column 113.333333 high, with its title, message and row one line each. `squeezed_text_below_lines` records
a text of one line, 20.333333 high, at offers of 30 and of 10. `squeezed_row_picture_and_text` records the picture at 172 by 86 and the text at 169.333333 by 181
in a row 360 wide.

The same column in an app (`Tests/SqueezedStacksApp/recorded-trees.json`) agrees. With the software keyboard up the stack is 477 points high, the message is one
line and the picture stays 120 high; dismissed, the stack is 778 and the message two lines again. `Tests/NashiBuildTests/test_squeezed_stacks_app.py` holds the
frames of the three steps on the target.

Not yet observed: the column at a height of 220, the second case of `squeezed_stack_height_360`. The padded card at its smallest, 201.333333, and the three gaps of 20
take 261.333333 with the picture and the spacers at nothing, so the recording tells what size the stack answers with when its views cannot fit, and what the picture
and the card then get.

Not probed: the order of two views of equal flexibility and different minimum answers; more than two views besides spacers where one that is served later has a
larger minimum than its share. A column of a text, a fixed view and a flexible view at heights between their minimum and ideal sums would settle both.

## Recorded by the first app's launch tree

`apps/clean-architecture-swiftui/recorded-trees.json`, step `launch`, shows controls in a bottom-trailing overlay of a 44-point view: a
`VStack` with toggles and two `HStack`s, each padded by 8 points at the sides. The stack is wider than its proposal, since a toggle
does not shrink below its switch and margin. The segmented control and the slider in the `HStack`s are 10 points wide and end 8 points
inside the 44-point view's trailing edge. The `HStack` was therefore placed with the 28 points of the proposal and not with the width of the
`VStack`. The target keeps the proposal across the axis of a `VStack` or `HStack` when the stack's own size exceeds it.

The switches start at x = 345.666667, where centering a 69-point toggle in the padded stack gives a half pixel. This agrees with D2.
The target rounds the corners of the UIKit views it places for controls to the nearest pixel. Frames that a `GeometryReader` reads stay
unrounded (S8 below).

Not probed: whether a proposal larger along the axis than the stack's size is kept; the same for a `ZStack`; which other views have
their corners rounded. The target keeps its earlier behavior for these.

## Follow-up probes awaiting oracle observation

- `spacer_layered_alone` records the global frames of a ZStack containing only a Spacer and its child, plus the fitted sizes for a 160 by 90 proposal and an unbounded proposal. These observations complement `spacer_layered`, which has a fixed sibling.
- `spacer_bounded_flexible_shares` measures three spacers with minima 8, 45 and 17 alongside a flexible rectangle bounded to widths 25 through 70. The 150 and 260 point stack proposals distinguish allocation of the remaining space from equal shares among all children.
- Color setup uses the documented `Color.init(_:)` from `UIColor` in place of the missing Color constants, and the three aspect ratios in each affected probe have an explicit `[CGFloat]` type. The layout questions and recorded quantities are unchanged.

### Group modifiers and overlay stacks

ViewCore D5 describes applying modifiers to each member of a Group. The first-app
recorded tree (`docs/first-app-trees.md`) shows distinct control origins. Layout
D6 describes horizontal and vertical stacks placing children along their own
axis, and D21 describes an overlay whose base view determines its layout.
Distribute frame and padding over Group members and keep the explicit axis of
an HStack or VStack built in an overlay, following those documented rules.

`overlay_group_modifiers` answers the grouped frame, padding and background case.
The 20-by-12 and 32-by-18 members each receive a 48-by-30 frame and five points
of padding on each side, producing two 58-by-40 member boxes. Both stacks use
seven points of explicit spacing between the members and the 14-by-10 neighbor.
The horizontal stack measures 144 by 40 and has content gaps of 39 and 20 along
its axis. The vertical stack measures 58 by 104 and has content gaps of 32 and
18. The 220-by-180 base remains the same in all four cases. With a Group background,
two 58-by-40 background frames coincide with the padded member boxes, and the
stack, member and neighbor frames remain unchanged. Distribute the background
on each member as well, preserving the enclosing stack's explicit spacing and
axis. The repaired probe uses `overlay(_:alignment:)` with its conditional content
built separately. The fresh oracle golden retains the frame and spacing results
for all four cases, and the target Layout judge reports 157/157 PASS, including
`overlay_group_modifiers`.

Unprobed are a Group with no members or one member under chained frame and padding
modifiers, and deeply nested explicit stacks inside overlays with flexible children
and noncenter alignment.
