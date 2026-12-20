<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Controls

Spec memo for `Button` with an action and a label, `ProgressView` in the circular style, `Image(uiImage:)` with `resizable()` and
`aspectRatio(contentMode:)`, `onTapGesture` and `blur(radius:)`. Evaluation is in [ViewCore](ViewCore.md), the general rules of size and place in
[Layout](Layout.md), the label's text in [Text](Text.md), the images themselves in [UIImage](../UIKit/UIImage.md), and the delivery of a touch in
[TouchEvents](../UIKit/TouchEvents.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/Controls.md).

The public oracle goldens are available. The recorded answers below supplement the documented behavior.

## Scope

What must match is the global frame of each view and its neighbors, the structural snapshot, and the `body` counts after each step, for views whose
updates come to rest and for ordinary sizes. Feedback that does not come to rest, and non-finite or degenerate input, are outside the bound; the gaps file
holds them. The set of probes closes after the second review round.

The area has two halves. What a probe in the oracle's host app can see is judged by probes. The action of a `Button` and of `onTapGesture` under a
tap cannot be seen there, since no probe can deliver a touch ([TouchEvents](../UIKit/TouchEvents.md)); it is built after the documentation below and shown on the
target by unit tests, and the gaps file names it as not verified against the oracle.

## Sources

Fetched 2026-12-20, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`, K for `https://developer.apple.com/documentation/uikit`.

| Tag | Page |
|---|---|
| [Button] [B.init] | S/button, S/button/init(action:label:) |
| [B.auto] [B.default] [B.less] | S/primitivebuttonstyle/automatic, S/defaultbuttonstyle, S/primitivebuttonstyle/borderless |
| [PV] [PV.init] | S/progressview, S/progressview/init() |
| [PVS] [PVS.auto] [PVS.circ] | S/progressviewstyle, S/progressviewstyle/automatic, S/progressviewstyle/circular |
| [Circ] [C.init] [C.tint] | S/circularprogressviewstyle, S/circularprogressviewstyle/init(), S/circularprogressviewstyle/init(tint:) |
| [V.pvs] | S/view/progressviewstyle(_:) |
| [Image] [I.ui] | S/image, S/image/init(uiimage:) |
| [resizable] [mode] | S/image/resizable(capinsets:resizingmode:), S/image/resizingmode |
| [render] | S/image/renderingmode(_:) |
| [fit] | S/fitting-images-into-available-space |
| [ratio] [ratio.size] [CM] | S/view/aspectratio(_:contentmode:)-6j7xz, S/view/aspectratio(_:contentmode:)-771ow, S/contentmode |
| [UI.size] [UI.ori] | K/uiimage/size, K/uiimage/imageorientation |
| [tap] [TapG] [gestures] | S/view/ontapgesture(count:perform:), S/tapgesture, S/adding-interactivity-with-gestures |
| [shape] [disabled] | S/view/contentshape(_:eofill:), S/view/disabled(_:) |
| [blur] | S/view/blur(radius:opaque:) |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2): [B.init] writes `ContentBuilder` for `ViewBuilder`, and [C.tint] is
deprecated from 27.3 in favor of `tint(_:)` on a view.

## Documented behavior

### Button

- D1. A button has an action and a label. The label may be any view [Button] [B.init].
- D2. On iOS a tap triggers the action [Button]. No page says at which moment of the touch, nor how far the finger may move.
- D3. The action closure is isolated to the main actor [B.init].
- D4. The look depends on the place of the button, its role and its style [Button]. With no style set and outside of a container that has its own rule, iOS uses the borderless
  style [B.auto], which adds no border [B.less]. Inside a container such as a list the style is the one for that container [B.auto].
- D5. A disabled view does not respond to a tap or a gesture. An outer `disabled(true)` wins over an inner `disabled(false)` [disabled]. The modifier is implemented in [Appearance](Appearance.md).

No page speaks of the size of a button, of its color, or of the proposal its label gets.

### Progress view

- D6. `ProgressView()` shows indeterminate progress without a label [PV.init] [PV].
- D7. `progressViewStyle(_:)` sets the style for all progress views in the view it is called on [V.pvs] [PVS].
- D8. `.circular` gives a `CircularProgressViewStyle` [PVS.circ] and is the form the type's page recommends [Circ]. `CircularProgressViewStyle()` creates the same type [C.init].
- D9. Where the system has no determinate circular form, which may be so outside of macOS, the circular style shows the indeterminate one [PV] [Circ].
- D10. Without a style, the automatic one is chosen by the initializer used and the context [PVS.auto].

No page gives the size of the indicator.

### Image

- D11. `Image(uiImage:)` wraps a `UIImage` [I.ui]. An image is resolved only when it is used in an environment [Image].
- D12. Without `resizable()` the image is shown at its own size, whatever it is offered. In a smaller frame it reaches beyond the frame, placed by the frame's alignment [fit].
- D13. The size of a `UIImage` is in points: pixels over scale, with the orientation taken into account [UI.size]. That `Image` uses this size is not said (I1).
- D14. `resizable()` makes the image take the size of its view, larger or smaller, each axis scaled on its own [fit] [Image]. The defaults are no cap insets and `.stretch` [resizable].
- D15. `capInsets` marks the parts at the edges that are not resized [resizable]. `.tile` is the other mode [mode].
- D16. `aspectRatio(contentMode:)` without a ratio keeps the view's own [ratio]; on a resizable image that is the ratio of the image [Image] [fit].
- D17. `.fit` fills the space on one axis and may leave some on the other. `.fill` fills it on both and may reach beyond it, unless the ratios agree [fit].
  Nothing is cut off without `clipped` [fit].
- D18. A ratio that is given replaces the view's own, if the view is resizable [ratio] [ratio.size].
- D19. A template image is drawn in the foreground color, an original one as it is [render].

### Tap gesture

- D20. `onTapGesture(count:perform:)` calls its action when the view is tapped `count` times, 1 by default [tap]. It applies to a view or a container [tap].
- D21. A gesture belongs to the view it is added to [gestures].
- D22. The shape for hit testing can be set with `contentShape` [shape]; what it is without that is not said. The modifier is implemented in the Shapes area. The hit region is not verified against the oracle.
- D23. The action of `onTapGesture` is not marked as isolated [tap], unlike that of a button.

### Blur

- D24. `blur(radius:opaque:)` blurs the rendering of the view with a Gaussian; a larger radius is more diffuse. With `opaque` false, the default, the result may be transparent [blur].

The page speaks of the rendering only and not of the layout. That size and frames stay as they are without the blur is therefore expected, not documented (B1).

## Declarations

- All members of the goal were declared before. Added with entries, both covered by the compile probe `compile_circular_style_members`:
  `ProgressViewStyle.circular`, for uses like `.progressViewStyle(.circular)`, and `CircularProgressViewStyle.init(tint:)`, which makes the type whole. What a tint does is
  not part of the goal; `init(tint:)` may keep trapping.
- `circular` is declared in an extension whose `Self` is `CircularProgressViewStyle`, as its page says.
- `Image`'s `body` is `Never`; `Button` and `ProgressView` have a body of an opaque type ([WitnessInventory](WitnessInventory.md)).
- `makeBody(configuration:)` of `ProgressViewStyle`, its `Body` and `Configuration` are not declared. Until they are, an app cannot write a style that works, and the target knows only the circular one.

### Which area the entries are under

`SwiftUI/Controls` keeps the entries of `CircularProgressViewStyle`, which is whole. The types that are not transcribed whole go to areas that are not targets:

| Area | Entries |
|---|---|
| `SwiftUI/Button` | `Button` |
| `SwiftUI/Image` | `Image`, and `Image.ResizingMode`, which is whole but nested in a type that is not |
| `SwiftUI/ProgressView` | `ProgressView` |
| `SwiftUI/ProgressViewStyle` | `ProgressViewStyle` |

The modifiers are under `SwiftUI/View`, as before. `ContentMode` is under `SwiftUI/Layout`.

## How to observe

- Mount in a hosting controller in a window, as the probes of ViewCore and Layout do. Take frames by a `GeometryReader` in the background of the view, the label and its neighbors.
- Build images in code, with no file: a `CGImage` from bytes, wrapped by `UIImage(cgImage:scale:orientation:)`. Use sizes whose sides differ, and colors that tell the four
  corners apart, so that a swap of the axes shows.
- A label of fixed size, such as a color in a frame, keeps the font out of the measurement. For a text label use the test font by `Font.custom(_:fixedSize:)`
  ([Text](Text.md), "How to observe"); put a size in the system font only under the tolerance of `SystemFont/`.
- Compare within one probe: the same label with and without the button around it, the same view with and without blur or gesture.
- The progress indicator moves forever. Record its size, its frame and the structure, and no pixels. Do not wait for it to end.
- No public call on the host runs an action. Do not look for recognizers or private views in order to reach one.

## Unspecified: confirm with a probe

### Button

- U1. The frame of a button around a fixed label: equal to the label's, or with padding or a minimum size (44 points is a candidate). For a label smaller than 44 points, and a larger one.
- U2. A flexible label (a color without a frame): whether the button passes the proposal on and takes all the space, as the label alone does. With a bounded and an unbounded proposal.
- U3. A label of two views: side by side with a distance, one under the other, or over one another. Candidates: as an `HStack`, as a `VStack`, or as a `ZStack`. Likewise an empty label: size
  zero, and whether the button takes stack spacing.
- U4. The distance of a button to a neighbor in a `VStack` and an `HStack` with default spacing: that of the label alone, or a fixed 8. With a color label and with a text label.
- U5. A text label: its size against the same `Text` alone; whether the font of the environment reaches it; whether the button sets a font, weight or multiline alignment of its own. Read `\.font` and
  `\.multilineTextAlignment` from a view inside the label.
- U6. The structural snapshot: whether a button makes a UIKit view or layer below the hosting view, and its class if public.
- U7. Evaluations of a label with its own `body` at mounting, when the owner's state changes but not the label's input, and when its input changes. The action closure is a new value each time: whether it makes the label be evaluated.
- U8. Whether preferences and state inside the label work as outside, and whether the label's state is kept when only the action changes.

### Progress view

- P1. The size of `ProgressView().progressViewStyle(CircularProgressViewStyle())` at a small, a large and an unbounded proposal: fixed, or flexible in a dimension. No page gives a number; record it.
- P2. The same without a style, with `.circular`, and with the style set on a container of two progress views: equal sizes or not.
- P3. The place in a larger and in a smaller frame: centered by the frame's rule or scaled.
- P4. The distance to a neighbor in both stacks with default spacing.
- P5. The structural snapshot: the UIKit views below the hosting view, their number, frames, and class where public (a `UIActivityIndicatorView` is a candidate).
- P6. `body` counts of the owner and a sibling after mounting and after further turns: whether the movement evaluates anything. One is expected.
- P7. A progress view replaced by other content and put back by a change of state: frames, counts and snapshot after each step.

### Image

- I1. The size without `resizable()`: the `size` of the `UIImage` in points. At scales 1, 2 and 3 with pixels that do not divide evenly (7 by 5): exact thirds or rounded to the pixel of the display. For the
  orientations `right` and `left`, with the axes swapped, or not.
- I2. Without `resizable()` in a smaller and in a larger frame, at each alignment: the size kept, and the place.
- I3. With `resizable()`: the size at a bounded proposal, at zero, and the ideal size where nothing bounds it, in both dimensions and in one. Candidates for the ideal: the size of the image, or 10 points as a color has.
- I4. `resizable()` in a stack beside a flexible and beside a fixed view: the share it gets. The distance to a neighbor with default spacing, for both forms: 8, or another.
- I5. `resizable().aspectRatio(contentMode:)` with `.fit` and `.fill`, images wider and taller than the space: the frame of the image, and the size its parent sees under `.fill`. Whether a fitted size that is
  no whole number of pixels is rounded, and to which side. Where one dimension has no bound.
- I6. Which ratio counts for an image turned by its orientation, and for a scale other than 1.
- I7. `aspectRatio(2, contentMode: .fit)` on a resizable image: the ratio given, or the image's. `aspectRatio(contentMode:)` on an image that is not resizable: size kept, or fitted.
- I8. The modifier order: `resizable().frame(...)` and `.aspectRatio` inside and outside of a frame.
- I9. `capInsets` and `.tile`: whether they change the size or the ideal size. The sum of the insets larger than the space is a candidate for a minimum.
- I10. An empty `UIImage()`: size zero, and whether `resizable()` still takes the space; the result of `aspectRatio(contentMode:)` on it, whose ratio does not exist. This is degenerate input; at most one probe of the first round.
- I11. The structural snapshot of a plain, a resizable and a fitted image: whether a UIKit view (a `UIImageView` is a candidate) or only a layer, and its frame.
- I12. Equality: `Image(uiImage: a) == Image(uiImage: a)` for the same object, for two objects of equal content, for different ones, and between the plain and the `resizable()` image; with other insets or mode.
- I13. Evaluations and frames when the state replaces the image by one of the same size, and by one of another size; a child that only stores an `Image`, when its parent is evaluated with an equal image.

### Tap gesture

- G1. Whether `onTapGesture` changes the frame of its view, the distance to a neighbor, or the proposal. Expected: no. On a fixed view, a flexible view, a text, and a stack.
- G2. On a container of several views, such as a `Group` of two: whether they stay separate children of the outer stack.
- G3. The structural snapshot with and without the modifier, and with `count` 2.
- G4. Evaluations of the modified view, when the owner's state changes but not the view's input; the action closure is new each time.

### Blur

- B1. The size, the frame and the distance to a neighbor, with radius 0, 2 and 20, and without the modifier. Expected: all equal. The same for `opaque: true`.
- B2. The structural snapshot for radius 0 and 2: whether the blur makes a further view or layer.
- B3. Counts and frames when the state changes the radius, from 0 to a positive one, between two positive ones, and back; whether the state inside the blurred view is kept.
- B4. On a container of several views: whether they stay separate children of the outer stack.
- B5. The pixels: how the radius relates to the standard deviation of the Gaussian, how far the blur reaches beyond the frame, and what it takes for the pixels outside of the view (clear, or the edge repeated; `opaque` may differ).
  A solid rectangle beside an empty area shows the profile of the edge at several radii. This is asked only if probes sample pixels; the goal speaks of sizes and frames.

## Not probed: actions under a tap

The target decides these by the documentation, and where it is silent by the choice in the last column. The unit tests assert the documented column only; the gaps file names all of it as not verified.

| Point | Documented | Choice where silent |
|---|---|---|
| A tap on a button | its action runs (D2) | once, when the finger is lifted |
| A tap on a view with `onTapGesture` | its action runs (D20) | once, when the tap is recognized |
| `count: 2` | runs after two taps (D20) | the target groups taps whose timestamps differ by at most 0.3 seconds |
| A tap outside | does not belong to the view (D21) | the region is the frame of the view or label; gaps between the children of a container are open |
| A gesture inside a button's label, or a button inside a view with a gesture | nothing said | the innermost one runs alone |
| A state written by the action | the view updates, as after any write ([ViewCore](ViewCore.md)) | |

What would settle them on the oracle is a real tap from outside the process, by XCUITest, at the center, at the edge and just beyond it, and in a gap between two children, with a counter on screen.

## Probe coverage

The public set measures fixed, flexible, empty and multi-child button labels, stack
spacing, the test-font environment and label updates. It measures circular progress
at different proposals, style inheritance, spacing, replacement and idle turns.
Image probes measure intrinsic point size and orientation, resizing proposals,
stack sharing, aspect fitting and filling, modifier order, cap insets, equality
and replacement. Gesture and blur probes measure layout, structure and updates,
including grouped children. The compile probes check the control signatures and
the circular style members.

The holdout set repeats behaviors from these public probes with different inputs:
fixed button labels and label updates, progress proposals and spacing, intrinsic
and resizable image offers and aspect filling, gesture layout and grouped children,
and blur layout and radius updates. Its sources are under `conformance/holdout/`.

I10 (an empty image) is deferred as degenerate input within the item's bound.
B5 (blur pixels) is deferred because this item observes size, frames and structure. On the target, rasterization of a visible nonzero-radius blur traps until Gaussian rendering is implemented.
The oracle measurements are recorded in the public goldens. After the setup colors were changed to use `Color(UIColor)` and the oracle goldens regenerated, the target judge reported all 56 public Controls probes passing. The target-only `SwiftUIAppSceneTests.testHostedControlTapActions` test passed independently.


## Recorded answers

- U1–U2: `button_small_label`, `button_large_label`, `button_flexible_label` and `button_unbounded_label` show the label and button have equal frames. The latter records an unbounded fit of 10 points in width, with safe-area insets included in the height.
- U3: `button_multiple_label_children` shows a horizontal sequence with an 8-point gap. `button_empty_label` shows a zero-size button with no spacing on either side.
- U4–U5: `button_hstack_spacing`, `button_vstack_spacing`, `button_text_horizontal_spacing` record 8-point gaps. `button_text_label` records adjacent text frames without a gap in the vertical stack. The text probes record the inherited custom font and centered multiline alignment inside the label, while the plain text retains trailing alignment.
- U6–U8: `button_small_label` has no UIKit children. `button_label_updates` records leaf counts 2, 2, 3 with owner counts 1, 2, 3 and a constant root count. Its label width remains 24 when the owner changes only the action, then becomes 25 when the label input changes, retaining the four-point state contribution from appearance.
- P1–P5: `progress_large_offer`, `progress_small_offer`, `progress_unbounded_offer`, `progress_style_scope`, `progress_hstack_spacing` and `progress_vstack_spacing` show a fixed 20-by-20 indicator, centered even in a smaller offer, with 8-point neighbor spacing. The style-scope probe shows equal automatic and explicit sizes. The structure has two nested private-class views enclosing one UIImageView.
- P6–P7: `progress_idle_counts` records root and sibling counts of 1 throughout idle turns, with unchanged frames. `progress_replacement` records counts, frames and tree through replacement.
- I1: `image_intrinsic_scale` records 7 by 5 at scale 1, 3.5 by 2.5 at scale 2, and 2.333333 by 1.666667 at scale 3. `image_intrinsic_orientation` records swapped dimensions for left and right orientations.
- I2–I4: `image_fixed_frame_alignment` and `image_plain_aspect` preserve intrinsic dimensions. `image_resizable_offer` and `image_stack_shares` show flexible sizing; the stack divides the space equally between a flexible color and resizable image. `image_resizable_ideal` and `image_resizable_unbounded_height` record fits with intrinsic dimensions in unspecified axes, including the safe-area insets in their reported heights.
- I5–I8: `image_aspect_fit_wide` records 100 by 50.684932 for a 100-by-80 offer; `image_aspect_fill_wide` records 157.837838 by 80. `image_aspect_orientation`, `image_explicit_ratio`, `image_aspect_unbounded` and `image_aspect_modifier_order` record the fitted frames for the orientation, explicit ratio, unbounded offer and modifier order respectively.
- I9–I11: `image_resizing_insets` records the offered size for both resizing modes; `image_tiled_ideal` records the same ideal fit as `image_resizable_ideal`. Image snapshots have no UIKit children.
- I12: `image_equality` records equality for the same UIImage object and inequality for distinct objects even with the same pixels, or for differing resizing configuration.
- I13: `image_equal_replacement` records child counts 1, 2, 3 even when the first update keeps the same image object. `image_replacement` records the same counts with a different same-size image, then a larger image.
- G1–G3: `tap_fixed_view`, `tap_flexible_view`, `tap_text_label`, `tap_stack`, `tap_group_children` and `tap_double_view` record unchanged layout and no UIKit children. Group members participate separately in the outer stack.
- G4: `tap_closure_updates` records unchanged counts and frames in all three captures.
- B1–B4: `blur_zero`, `blur_small_radius`, `blur_radius_layout`, `blur_opaque_layout`, `blur_radius_updates` and `blur_group_children` record unchanged sizes and no UIKit children. Group members remain separate stack children. The radius update records leaf counts 2, 2, 2 and owner counts 1, 2, 3.

## Not probed

I10 and B5 remain outside the goal as stated above. B3 records the radius sequence 0, 2, 9, leaving the return from a positive value to zero unmeasured. The touch tests use the target's own hit regions and timestamps. The oracle does not establish a tap interval or movement threshold.
