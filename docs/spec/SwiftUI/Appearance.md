<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Appearance

Spec memo for `overlay(_:alignment:)`, `background(_:ignoresSafeAreaEdges:)`, `opacity(_:)`, `blur(radius:opaque:)`, `offset`, `disabled(_:)`,
`flipsForRightToLeftLayoutDirection(_:)`, the deprecated `animation(_:)` with `Animation.default`, `Animation.linear` and `delay(_:)`, and `withAnimation`.
Evaluation is in [ViewCore](ViewCore.md), the rules of size and place in [Layout](Layout.md), the writes of state in [Updates](Updates.md), the layout of a blur in
[Controls](Controls.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/Appearance.md).

The oracle has run for this area. The answers below cite its public goldens.

## Scope

What must match is the global frame of each view and its neighbors, the structural snapshot, and the `body` counts after each step, for views whose updates come to rest and
for ordinary sizes. An animated change is compared at rest only: the target gives the final state at once. The set of probes closes after the second review round.

## Sources

Fetched 2026-12-20, one page at a time, the documentation in its JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [overlay] | S/view/overlay(_:alignment:) |
| [bg.style] | S/view/background(_:ignoressafeareaedges:) |
| [opacity] [hidden] | S/view/opacity(_:), S/view/hidden() |
| [blur] | S/view/blur(radius:opaque:) |
| [offset] [offset.size] | S/view/offset(x:y:), S/view/offset(_:) |
| [disabled] [isEnabled] | S/view/disabled(_:), S/environmentvalues/isenabled |
| [flips] [dir] [env] | S/view/flipsforrighttoleftlayoutdirection(_:), S/environmentvalues/layoutdirection, S/view/environment(_:_:) |
| [anim] | S/view/animation(_:)-1hc0p, deprecated from iOS 15.0 |
| [anim.eq] [anim.value] | S/view/animation(_:), for an `Equatable` view; S/view/animation(_:value:) |
| [Animation] [A.default] [A.linear] [A.linear.d] [A.ease.d] [A.delay] | S/animation, S/animation/default, S/animation/linear, S/animation/linear(duration:), S/animation/easeinout(duration:), S/animation/delay(_:) |
| [with] [withT] [Transaction] | S/withanimation(_:_:), S/withtransaction(_:_:), S/transaction |
| [Animatable] | S/animatable |
| [W10156] | https://developer.apple.com/videos/play/wwdc2023/10156/ |
| [W10022] | https://developer.apple.com/videos/play/wwdc2021/10022/ |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2): [overlay] is deprecated from 27.3 only.

## Documented behavior

### Overlay and background

- D1. An overlay is drawn in front of the modified view. The modified view alone gives the layout of the result [overlay].
- D2. `alignment` places the overlay in relation to the modified view; the default is the center [overlay]. The page does not say what size the overlay is proposed. For a background it
  is the size of the view (D19 of [Layout](Layout.md)), and the same is expected here (O1).
- D3. A style as background fills the bounds of the view it is called on, with the padding inside it, and is drawn behind it [bg.style].
- D4. That background ignores the safe area at the given edges, by default at all; the empty set respects it everywhere [bg.style].
- D5. The background is limited to the container shape, where one is set [bg.style]. `containerShape(_:)` is not declared.

### Opacity

- D6. `opacity(_:)` takes a value from 0, transparent, to 1, opaque. Applied more than once, the values multiply [opacity].
- D7. An opacity of 1 has no effect on what is drawn. Keeping one view and changing its opacity, in place of a branch, keeps one identity [W10022], so the state
  of the view is expected to be kept (T3).

No page says that a view at opacity 0 is built and laid out; [hidden] says it of `hidden()` alone. The goal requires it; T1 and T2 record it.

### Blur

- D8. The blur applies to the rendering of the view [blur]. What the layout does is recorded, see below.

### Offset

- D9. `offset(x:y:)` moves what is shown by the two distances, which are 0 by default [offset]. `offset(_:)` does the same with a `CGSize` [offset.size].
- D10. The view keeps its original dimensions. A modifier written after the offset surrounds the original place, one written before it moves along [offset] [offset.size].

The example of the pages moves right and down for positive values. No page says whether a right-to-left direction changes the sign of `x` (F4).

### Disabled

- D11. `disabled(true)` makes a view and what it contains not respond to a tap or another gesture [disabled].
- D12. On a container it wins over the modifier on a view within: an outer `true` disables also a view with its own `disabled(false)` [disabled]. The page shows this
  direction only; an outer `false` around an inner `true` is open (E2).
- D13. `EnvironmentValues.isEnabled` tells whether the view of that environment allows interaction. Its default is `true`, and it can be set [isEnabled].

No page says that `disabled(_:)` writes `isEnabled`, nor that it leaves the layout as it is.

### Right-to-left

- D14. With `enabled` true, the contents of the view are mirrored horizontally where the layout direction is right to left. Without the modifier a view is not mirrored, since
  its layout already adjusts [flips].
- D15. The direction is the environment's `layoutDirection`; `environment(_:_:)` overrides it for a view [flips] [dir].

The page says nothing of a left-to-right direction beyond the condition: there the modifier is expected to do nothing.

### Animation

- D16. `withAnimation` runs its closure with the animation set in the current transaction of the thread, and returns the closure's result [with]. It rethrows [with]. The default
  argument is `Animation.default` [with].
- D17. A change of state opens a transaction; when it closes, `body` of the stale views is called and gives the new values, with and without an animation [W10156]. An attribute that can be
  animated then interpolates from the old to the new value on its own, for built-in effects without calling code of the app [W10156].
- D18. A view that itself conforms to `Animatable` has its `body` called for every frame [W10156] [Animatable].
- D19. `animation(_:)` without a value applies its animation to every animatable value in the view it is called on, with the views within [anim]. It overrides the animation of
  the transaction, if there is one, whenever `body` is called [W10156, said of setting it in the transaction modifier].
- D20. `Animation.default` is, since iOS 17, a spring with response 0.55, damping fraction 1 and blend duration 0 [A.default].
- D21. `Animation.linear` has constant speed and lasts 0.35 seconds [A.linear]; `linear(duration:)` and `easeInOut(duration:)` last the given number of seconds [A.linear.d] [A.ease.d].
- D22. `delay(_:)` gives an animation that starts the given number of seconds later [A.delay].
- D23. `Animation.default` equals only itself, and not an animation with the same curve made in another way [A.default].
- D24. An animation of `nil` means no animation. This is written of the other two forms [anim.eq] [anim.value] and expected of [anim] and [with] too.

## Recorded by earlier areas

The window of these probes is 402 x 874 points with a safe area from y 62 to y 840.

- `SwiftUI/Controls/blur_zero`, `blur_small_radius`, `blur_radius_layout`, `blur_opaque_layout` and `blur_group_children`: a blur changes no size or frame and makes no UIKit child;
  members of a group stay separate children of the outer stack. `blur_radius_updates`: the blurred leaf is not evaluated again when only the radius changes.
- `SwiftUI/Layout/background_large_alignment`, `background_small_alignment`, `background_preference_order` (the background's value before the view's) and `background_overload`: the rules of a view
  as background, and that `background(Color)` takes the overload for a style.
- `SwiftUI/Layout/background_style_safe_area`: the frame of the view in front is not changed by a style behind it.
- `SwiftUI/Layout/right_to_left` and `right_to_left_frame`: with the direction right to left, the children of an `HStack` run from right to left, and leading alignment in a frame puts the child at the
  right edge; the global frames show it. A probe of the mirroring has to tell this rearrangement from a mirror.
- `SwiftUI/Layout/hidden_siblings`: a hidden view keeps its size and its preferences reach the parent.

`blur(radius:opaque:)` and `background(_:ignoresSafeAreaEdges:)` have their layout on the target from those areas. This area asks only what is below.

## Declarations

- All members of the goal were declared before. Added with entries: `View.offset(_:)` for a `CGSize`, since the goal names `offset` without a form, and
  `EnvironmentValues.isEnabled`, the documented value by which a probe may see `disabled(_:)` without a tap. Both have compile probes in this area.
- The entries are under `SwiftUI/View`, `SwiftUI/EnvironmentValues` and `SwiftUI/Animation`, which are not target areas, because `View`, `EnvironmentValues`, `Animation` and `Transaction`
  are not transcribed whole. `SwiftUI/Appearance` has no entry of its own. The compile probes of the entries declared before are in `SwiftUI/FirstAppInventory`.
- `animation(_:)` exists twice: the deprecated one for every view and one for an `Equatable` view from iOS 15.0 [anim.eq]. Only the first is declared. Probes call it on views that are not `Equatable`.
- `overlay(_:ignoresSafeAreaEdges:)` for a style is recorded under `SwiftUI/View` with a compile probe, following O6 and the oracle observation below. The target implements the color style with the same safe-area handling as the style background, drawn in front. The introduction version is unverified.

## How to observe

- Mount in a hosting controller in a window, as the probes of [Layout](Layout.md) and [Controls](Controls.md) do. Take frames by a `GeometryReader` in the background of the view, the
  overlay and the neighbors.
- A step with an animation: change the state, then run the run loop until the change is at rest, and record only then. `Animation.linear` is at rest after 0.35 seconds plus the delay,
  `linear(duration:)` after its duration plus the delay. The default spring has no end time in any page: give it at least 2 seconds. Add a margin of at least half a second to all. Keep
  delays to a few tenths of a second.
- Do not record, after an animated step, how often the closure of a `GeometryReader` or the action of `onPreferenceChange` ran, nor a list of the frames they saw: both may run for every frame
  drawn. Keep the last frame only. Count evaluations of views that have their own `body` and are not `Animatable`.
- Compare within one probe: the same change without and with the animation, the same view with and without the modifier.
- A style in a background or an overlay is no view and has no frame to take. Its reach is in pixels, which the goal does not ask.
- Set the direction by `.environment(\.layoutDirection, .rightToLeft)`.

## Unspecified: confirm with a probe

### Overlay

- O1. The proposal an overlay gets: a flexible overlay (a color without a frame, or a `GeometryReader`) over a view of fixed size takes exactly that size, or another.
- O2. An overlay of fixed size smaller than its view, and one larger, at the nine alignments: the overlay's frame; the view's frame and its neighbors' must not change. Whether the larger one overhangs by the alignment, as a background does.
- O3. Nested overlays, and an overlay before and after padding: to which frame each belongs.
- O4. A `Group` of two views as the overlay: over one another, each aligned on its own, or stacked. And an overlay called on a `Group` of two views in a stack: one overlay for each member, or one for both.
- O5. The order in which `reduce` sees the view's preference and the overlay's: the view first is expected, as the overlay is in front. Whether the overlay's preference reaches the parent.
- O6. Whether `overlay(Color.red)` takes the form for a view or the one for a style: compare `type(of:)` of it with that of `overlay(Color.red, alignment: .center)`, and record only whether they are equal. For a
  background the style won. The oracle golden for `SwiftUI/Appearance/overlay_overload` records false: the implicit color form and explicit alignment form return distinct types. The probe compares metatype identity through independent generic parameters. The compile probe exercises the additional style form with explicit safe-area edges; its oracle golden records successful compilation. The official page is https://developer.apple.com/documentation/swiftui/view/overlay(_:ignoressafeareaedges:).
- O7. Evaluations: a view with its own `body` as the overlay when only the input of the view below changes, and the reverse. Whether the state of both is kept.
- O8. An overlay that comes and goes by an optional or an `if`: frames and counts after each step, and whether the view below keeps its state.

### Background of a style

- K1. `ignoresSafeAreaEdges` with the empty set, with `.top` and with the default, on a view that touches the edge of the safe area: the frames of the view and its neighbors are equal in all three.
- K2. A change of the style by the state: the counts of the modified view when its own input is unchanged.

### Opacity

- T1. Opacity 0, 0.5, 1 and no modifier: size, frame, and distance to a neighbor. All equal is expected.
- T2. At opacity 0: whether `body` of the view is evaluated at mounting and after a change of its input as often as at opacity 1, whether `onAppear` runs, and whether its preferences reach the parent.
- T3. The state changes the opacity from 1 to 0 and back: the counts of the modified view, whether its state is kept, and whether `onDisappear` or a second `onAppear` runs.
- T4. The structural snapshot for 0, 0.5 and 1: whether there is a UIKit view below the hosting view, and whether its `alpha` shows the value. A color and a text.
- T5. On a `Group` of two views in a stack: whether they stay separate children.

### Offset

- F1. The frame of the moved view, taken by a reader inside the offset (written before it), and by one outside (written after it). Inside: moved by the distances. Outside: the original place.
- F2. The size of the view and the distance to its neighbors in a stack, for positive, negative and fractional distances: unchanged. Whether a fraction that is no whole pixel shows exact in the global frame, or rounded.
- F3. `offset(_:)` with a `CGSize` against `offset(x:y:)` with the same numbers, and `offset()` without arguments against no modifier. Two offsets one after the other against their sum.
- F4. With the direction right to left: a positive `x` moves to the right still, or to the left.
- F5. A change of the offset by the state: counts of the moved view and its frames; a moved view with its own overlay and background, which are expected to move along if written before.
- F6. On a `Group` of two views in a stack: whether each is moved and stays a separate child.

### Disabled

- E1. `isEnabled` read by a view: without the modifier, under `disabled(true)`, under `disabled(false)`.
- E2. Nested: all four pairs of outer and inner. D12 gives `false` for an outer `true` with an inner `false`. For an outer `false` with an inner `true`, either `false`, if the values combine, or `true`, if the outer one wins in both directions.
- E3. `environment(\.isEnabled, true)` inside `disabled(true)`, and `environment(\.isEnabled, false)` outside of `disabled(false)`: whether `disabled` combines with the value found, and whether writing it directly undoes it.
- E4. Frames and snapshot of a fixed view, a text, a button and a view with a tap gesture, with and without the modifier. Equal frames are expected.
- E5. The state changes the argument: counts of a child that reads `isEnabled`, and of one that does not. The state of both is expected to be kept.

### Right-to-left

- L1. With the direction left to right: the modifier with `true` and with `false`, against none: size, frames, snapshot. All equal is expected.
- L2. With the direction right to left: the frame of the view itself and of its neighbors. Expected to be unchanged, since a mirror about the center keeps the bounds.
- L3. With the direction right to left and `enabled` true: the global frame a reader gives for an off-center child of the mirrored view: mirrored, or as if the modifier were not there. It is the one trace of
  the mirroring that a frame may show.
- L4. The `layoutDirection` that a view inside the modifier reads: unchanged, or left to right.

### Animation

- N1. `withAnimation` runs its closure exactly once, before it returns, and gives its result, with the default argument, with `nil`, and with `.linear`; also when no view is mounted.
- N2. A closure that throws: the error reaches the caller, and a state written before the throw is shown.
- N3. A frame, an offset, an opacity and a padding changed in `withAnimation`, with `.default`, `.linear`, `.linear.delay(0.2)` and `nil`: the frames at rest equal those of the same change without it.
- N4. The `body` counts of the owner and of a child with changed input at rest, against the same change without an animation. Equal is expected (D17); the hosting view's layout during the animation may add evaluations.
- N5. `animation(_:)` on a view at mounting: size, frames and snapshot equal to the view without it.
- N6. `animation(.linear)`, `animation(.default)`, `animation(.linear.delay(0.2))` and `animation(nil)` on a view whose frame, offset or opacity changes: frames and counts at rest. Also with a change made inside `withAnimation`, which the modifier overrides.
- N7. A view inserted and one removed by an `if` in `withAnimation`: at rest the removed one is gone, the neighbors have moved, and `onAppear` and `onDisappear` each ran once. Not recorded: when.
- N8. Two changes one after the other, the second before the first is at rest: the final state is that of the second.
- N9. Several writes in one closure, and nested `withAnimation`: whether the owner is evaluated once for all.
- N10. A state written in `withAnimation` from `onAppear`: frames and counts at rest.
- N11. Equality: `Animation.default == .default`, and `.linear` against `.linear`, `.linear(duration: 0.35)`, `.linear(duration: 1)`, `.default`, `.linear.delay(0)`, `.linear.delay(0.5)`; two equal delays; `.linear.delay(0.2).delay(0.3)` against `.linear.delay(0.5)`.
  For equal pairs, whether the hash values agree. Only D23 is documented.

## Not probed

- Taps. No probe can deliver a touch in the oracle's host app ([TouchEvents](../UIKit/TouchEvents.md)). The target decides by the documentation where it speaks, and unit tests assert only that:

| Point | Documented | Where silent |
|---|---|---|
| A tap on a button, or on a view with a tap gesture, under `disabled(true)` | no action runs (D11, D12) | |
| A tap on the place where an offset view is shown | the shown contents are shifted (D9) | that the region for a tap moves along is a choice |
| A tap on a view at opacity 0 | nothing said | a choice; UIKit skips a view whose alpha is below 0.01 ([TouchEvents](../UIKit/TouchEvents.md), D4) |
| A tap on an overlay over a button | nothing said | a choice |

  What would settle them is a tap from outside the process, by XCUITest, on each, with a counter on screen.
- The text of `Animation`'s `description` and `debugDescription`, and the children of its `customMirror`. No rule generates them; the inputs would be every static member and modifier of `Animation`, and that domain must
  be recorded whole (R68).
- Everything between the start and the end of an animation: frames at given times, the order of `onDisappear` and the end of a removal, and the number of frames drawn. The inputs would be a sample of the presentation at fixed times.
- Pixels: the profile of a blur (B5 of [Controls](Controls.md)), the mirrored drawing of an asymmetric image under a right-to-left direction, the blending of two opacities, and the reach of a style into the safe area.

## Baseline probe coverage

The public set covers the documented modifiers, preference propagation and ordering,
fixed and flexible layer proposals, nested and grouped views, safe-area style edges,
opacity lifecycle and identity, offset composition and frames, enabled environment
propagation, layout direction, and animation closure semantics and settled updates.
The reserved sample uses different sizes and inputs for the same behaviors in
overlay, style background, opacity, blur, offset, disabled, direction flipping,
and linear animation and animation equality.

R19 limits a probe to one second. The default spring's two-second settling interval
cannot be observed within that limit. The default animation is therefore exercised
at mounting, by closure execution and equality; spring-driven frame changes at
rest remain to be settled by a bounded oracle observation. Delayed frame updates
use a 0.1-second linear animation with a 0.2-second delay to leave settling margin.

## Dark style of the system's parts (M10)

`UIUserInterfaceStyle.dark` set on the window ([overrideUserInterfaceStyle](https://developer.apple.com/documentation/uikit/uiview/overrideuserinterfacestyle)) is
observed by pixels of `drawHierarchy`. Values are in steps of 255, over the black ground.

| Public probe | Answer |
|---|---|
| `SystemFont/dark_navigation_bar_points` | a text button's shape is (25, 25, 25) inside, its top rim (50, 50, 50), its text at most (243, 243, 243); the large title is white |
| `SystemFont/dark_back_button_points` | the back button's circle is (25, 25, 25) and the brightest pixel of its mark (244, 243, 244); the tinted button is not verified |
| `Appearance/dark_lines_grounds_points` | a list's separator is (56, 56, 59), its row (28, 28, 30), its ground and an empty list's black; a `Divider` is (50, 50, 53), explained [below](#divider-over-three-grounds) |
| `Appearance/dark_toggle_slider_points` | a switch's track is (48, 209, 88) on and (70, 70, 73) off, its thumb white; a slider's thumb is white, its filled track (0, 145, 255), the rest (25, 25, 25) |
| `SystemFont/dark_search_field_points` | none: the oracle's runs did not agree (quarantined) |
| `SystemFont/dark_picker_progress_points` | a segmented picker's track is (28, 28, 31), its selected segment (90, 90, 95) and its titles white; the brightest spoke of `ProgressView` is (110, 110, 114) |

The holdout samples the segmented picker and `ProgressView`, and the switches and the slider, with other inputs.

## `Divider` over three grounds

`Appearance/light_divider_white_ground`, `light_divider_black_ground` and `light_divider_colored_ground` draw a horizontal and a vertical `Divider` with the
window's [overrideUserInterfaceStyle](https://developer.apple.com/documentation/uikit/uiview/overrideuserinterfacestyle) set to light, each line centered between
two pixels; the white one also draws the horizontal line in the dark style. Each line covers one pixel across, the same color in both directions.

| Ground | Light line | Dark line |
|---|---|---|
| white (255, 255, 255) | (198, 198, 200) | (152, 152, 155) |
| black | (17, 17, 19) | (50, 50, 53), from `dark_lines_grounds_points` |
| (255, 102, 0) | (198, 90, 19) | not asked |

A line is therefore (60, 60, 67) at opacity 0.29 in the light style and (84, 84, 88) at 0.6 in the dark style, composited over the ground. `UIColor.separator`
records other opacities ([ElevatedLevel](../UIKit/ElevatedLevel.md)).

## Oracle answers used in the implementation

- F4 (`offset_right_to_left`): positive horizontal offset moves to the left in RTL.
- E3 (`disabled_explicit_environment`): a direct inner environment assignment can re-enable interaction; an outer false remains false under disabled(false).
- N11 (`animation_equality`): linear equals linear(duration: 0.35), but delay(0) differs from linear and two nested delays differ from their summed delay. Equal animations have equal hashes.
- O6 (`overlay_overload`): the implicit alignment call and explicit alignment call have distinct types.
- L3 (`flips_right_to_left`): the child retains its layout direction and leading position, with a fractional change in global origin when enabled. The target leaves the unmirrored layout coordinates intact.
- O1–O2 (`overlay_flexible`, `overlay_small_alignments`, `overlay_large_alignments`): the overlay is proposed the base dimensions, and placement uses the alignment without changing the measured base. O3 (`overlay_padding_order`): the bounds at the modifier position determine the overlay placement.
- O4 (`overlay_group_base`, `overlay_group_content`): a grouped base remains separate stack children; a grouped overlay is aligned as a collection of overlapping children. O5 (`overlay_preference_order`): the base is reduced before the overlay.
- T1–T5 (`opacity_layout`, `opacity_zero_input`, `opacity_update`, `opacity_text_tree`, `opacity_group`): opacity does not remove the layout or preference values; the zero-opacity child appears once and changes size with its input. The host snapshot has no added UIKit child or changed host alpha. Group members remain distinct.
- F1–F3 (`offset_frames`, `offset_overloads`): the inner frame translates by the exact distance, including fractional distances; the outer frame and neighbor remain in their place. F6 (`offset_group`): the group retains distinct members.
- E1–E2 (`disabled_environment`, `disabled_nested`): the inherited enabled value is true only when neither nested modifier disables it.
- N1 (`with_animation_return`): the three calls return 11, 22 and 33 and execute their closures three times total. At rest the target intentionally uses ordinary state updates, without interpolation.
- N9 (`with_animation_nested`): the oracle records four cumulative owner and five front evaluations after three increments with an intervening `withAnimation(nil)`. The front height is 26, corresponding to two increments in the view's frame formula. This contradicts the initial expectation of one additional owner evaluation. No underlying final state value is recorded. The target coalesces the three increments and renders height 27.
- N10 (`with_animation_appear`): the oracle records three front evaluations and width 40 after the root's animated appearance write and leaf's unanimated appearance write. The target executes the state writes and records two front evaluations and width 45. These two settled discrepancies are recorded in the gaps file. A direct record of both state values and their changes, together with the eventual frames for simultaneous appearance and nested animation transactions, would distinguish a deferred presentation change from a state change; no further probe is requested under the item's bound.
