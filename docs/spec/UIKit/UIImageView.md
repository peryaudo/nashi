<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIImageView

Spec memo for the view that shows an image: its images and highlight, its sizes, what its layer holds
for each content mode, the tint of template images and the animation properties as values
(PROMPT.md §7.6 step 2).

State of this memo (2026-12-20): documented behavior and simulator observations from the committed
public goldens, with the ordinary bitmap slice implemented on the target. Target results are recorded
in the known-gaps memo.

## Sources

Read 2026-12-19 from developer.apple.com, at most one page per second, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`. `K` stands for
`https://developer.apple.com/documentation/uikit`, `IV` for `K/uiimageview`.

| Tag | Page |
|---|---|
| [IV] | IV |
| [init] | IV/init(image:), IV/init(image:highlightedimage:) |
| [image] | IV/image |
| [hi] | IV/highlightedimage |
| [isHi] | IV/ishighlighted |
| [user] | IV/isuserinteractionenabled |
| [tint] | IV/tintcolor |
| [Vtint] | K/uiview/tintcolor |
| [anim] | IV/animationimages, IV/highlightedanimationimages |
| [dur] | IV/animationduration |
| [count] | IV/animationrepeatcount |
| [run] | IV/startanimating(), IV/stopanimating(), IV/isanimating |
| [animated] | K/uiimage/animatedimage(with:duration:), K/uiimage/images, K/uiimage/duration |
| [fits] | K/uiview/sizethatfits(_:) |
| [toFit] | K/uiview/sizetofit() |
| [intr] | K/uiview/intrinsiccontentsize |
| [mode] | K/uiview/contentmode-swift.property, K/uiview/contentmode-swift.enum, with the pages of `scaleToFill`, `scaleAspectFit`, `scaleAspectFill`, `redraw`, `center`, `top`, `topLeft` |
| [symbol] | IV/preferredsymbolconfiguration and the pages of the eight symbol effect methods |
| [range] | IV/imagedynamicrange, IV/preferredimagedynamicrange |
| [a11y] | K/uiaccessibilitycontentsizecategoryimageadjusting and the page of its one property |
| [tv] | IV/adjustsimagewhenancestorfocused, IV/focusedframeguide, IV/masksfocuseffecttocontents, IV/overlaycontentview |

Oracle answers of other areas used below, by their memo: [DrawRect](DrawRect.md) (the layer's gravity per
content mode of a plain view, Q3–Q4), [UIImage](UIImage.md) (the images themselves) and
[LayerContents](../QuartzCore/LayerContents.md) (how a layer places its contents).

## Scope

The entries of `api-docs/UIKit.json` with `"area": "UIKit/UIImageView"`: the class with every member and
conformance its page lists, so `membersTranscribed` is true.

- Specified here: the two initializers, `image`, `highlightedImage`, `isHighlighted`, `tintColor`,
  `isUserInteractionEnabled`, and the seven animation members.
- `intrinsicContentSize`, `sizeThatFits(_:)`, `sizeToFit()`, `contentMode`, `init(frame:)` and the other
  inherited members have their entries under `UIKit/UIView`, `ContentMode.rawValue` under
  `UIKit/DrawRect`. They are used here without entries of their own.
- Entries for the inventory only, observed by compile probes and nothing else: the symbol configuration
  and the eight symbol effect methods [symbol], the two dynamic range properties [range], and
  `adjustsImageSizeForAccessibilityContentSizeCategory` [a11y].
- The four tvOS members [tv] have a null iOS version and a null `compileProbe`.
- `Copyable` and `Escapable`, which the page lists, have no entry, as in `UIKit/UIView`. The versions of
  the inherited conformances are those of the `UIView` entries. `CLBodyIdentifiable` and
  `CMBodyIdentifiable` start after the pinned iOS 26.2 and have no compile probe.

**Compile probes.** Each entry names its probe. All conformances share
`compile_conformances_UIImageView`. The three overloads of `addSymbolEffect` and of `removeSymbolEffect`
differ only in the constraint on the effect. The suffix of the probe name says which: `indefinite`,
`discrete` or `discrete_indefinite`. Their probes call them with an effect of a type that has exactly
those conformances, or through a generic function with that constraint, and need `import Symbols`.
`UISymbolEffectCompletion` and `UISymbolEffectCompletionContext` have entries here; the types of
`Symbols` are in [SymbolEffects](../Symbols/SymbolEffects.md).

## Documented behavior

Creation
- D1. The initializers take optional images, give the view its initial size from them, and set
  `isUserInteractionEnabled` to false. [init] False is the default for the class as a whole. [user]
- D2. An animated image with a positive duration starts to play by itself when given to an
  initializer. [init]
- D3. `image` and `highlightedImage` are nil unless given to an initializer. [image] [hi]

Which image shows
- D4. Not highlighted: `image`, or `animationImages` when that holds images. [image] [anim]
- D5. Highlighted: `highlightedImage`, or `highlightedAnimationImages` when that holds images. [hi] [isHi]
- D6. Highlighted with both highlighted properties nil: the ordinary ones. [isHi] The page of `image` says
  that the view then applies a default highlight to the image; that of `isHighlighted` mentions no
  change of its look. [image]
- D7. The two array properties are nil by default and may hold one image several times. A value other
  than nil hides the still image. [anim]

Size
- D8. Setting `image` does not resize the view; `sizeToFit()` does, afterwards. [image]
- D9. `sizeThatFits(_:)` of an image view gives the size of the image it is showing, and resizes
  nothing. [fits] `sizeToFit()` applies what `sizeThatFits(_:)` returns. [toFit]
- D10. `intrinsicContentSize` is the natural size from the view's own properties and does not depend on
  its frame; an axis without one has `noIntrinsicMetric`. No page says what it is for an image
  view. [intr]

Content mode
- D11. The default is `scaleToFill`. [mode] For an image without cap insets the mode alone decides how it is
  shown: the two aspect modes keep the proportions, `scaleToFill` does not, every other mode places it
  unscaled. [IV]
- D12. With cap insets, they say which parts are scaled; `scaleToFill` is the usual mode then. [IV]
- D13. `scaleAspectFit` leaves the rest of the bounds transparent. `scaleAspectFill` may cut part of the
  image off; whether anything is cut without `clipsToBounds` is not said. [mode]
- D14. The class does not draw through `draw(_:)`. [IV]

Transparency
- D15. The image is composited onto the view's background, which shows through where the image is
  transparent. [IV]
- D16. Of a nonopaque view, the alpha of each pixel is multiplied by the view's `alpha`. The page says
  that an opaque one ignores its `alpha`. [IV]

Tint
- D17. The tint color applies to template images. [tint] The page gives nil as the default; that of
  `UIView` says that the property reads as the first color set going up the hierarchy, and else as one
  the system defines. [Vtint]
- D18. The rendering mode of the image decides whether it is a template ([UIImage](UIImage.md) D12–D13).

Animation properties
- D19. `animationDuration` is in seconds and 0 by default, which stands for 1/30 of a second per
  image. [dur] `animationRepeatCount` is 0 by default, which repeats without end. [count]
- D20. `startAnimating()` always starts at the first image; `isAnimating` says whether the animation
  runs. [run]
- D21. An image made by `animatedImage(with:duration:)` is said to have the same result as its images
  assigned to `animationImages`. [IV]

## Observed content placement model

The public samples support the following placement model for ordinary images. With an image of
size (w, h) in points and bounds (W, H), y down, the image fills this rectangle:

| Mode | Size | Origin | UIImageView layer gravity |
|---|---|---|---|
| `scaleToFill` | (W, H) | (0, 0) | `resize` |
| `redraw` | according to previous gravity | according to previous gravity | unchanged |
| `scaleAspectFit` | s(w, h), s = min(W/w, H/h) | centered | `resizeAspect` |
| `scaleAspectFill` | s(w, h), s = max(W/w, H/h) | centered | `resizeAspectFill` |
| `center` | (w, h) | centered | `center` |
| `top`, `bottom` | (w, h) | ((W - w)/2, 0), ((W - w)/2, H - h) | `bottom`, `top` |
| `left`, `right` | (w, h) | (0, (H - h)/2), (W - w, (H - h)/2) | `left`, `right` |
| `topLeft`, `topRight` | (w, h) | (0, 0), (W - w, 0) | `bottomLeft`, `bottomRight` |
| `bottomLeft`, `bottomRight` | (w, h) | (0, H - h), (W - w, H - h) | `topLeft`, `topRight` |

The gravity column is observed in `content_modes_layer` and `window_modes_0_3`,
`window_modes_4_8`, `window_modes_9_12`. Redraw enables
`needsDisplayOnBoundsChange` and preserves the preceding gravity (see Q12).

For a 32×16 point image in 96×80: `scaleAspectFit` fills (0, 16, 96, 48), `scaleAspectFill` (-32, 0, 160, 80),
`center` (32, 32, 32, 16).

## How the probes should record

- **Images**, from bytes the probe states, row 0 at the top, sRGB, 8 bits, `premultipliedLast`:

| Image | Pixels | Scale | Content |
|---|---|---|---|
| A | 32×16 | 1 | four columns, two rows of flat 8×8 cells; row 0 red, green, blue, yellow; row 1 cyan, magenta, (102, 102, 102), (255, 102, 0) |
| B | 64×32 | 2 | as A, cells 16×16 |
| H | 24×40 | 1 | three columns, five rows of flat 8×8 cells, none of a color in A |
| T | 32×16 | 1 | as A, row 0 with alpha 0, 51, 153, 255, row 1 opaque |
| N | 32×32 | 1 | columns and rows of 8, 16, 8; nine colors; cap insets of 8 on every side |

- A and H differ in both sides and in which is longer, so that a size tells which image it came from. B has
  A's size in points and other pixels, so that points and pixels are told apart.
- **The layer row.** For every case record together: whether `layer.contents` is nil, a `CGImage`, a `UIImage`
  or something else; when it is a `CGImage`, its width and height and whether it is the image's `cgImage`
  (`===`); `contentsGravity`, `contentsScale`, `contentsRect`, `contentsCenter`, `isOpaque`,
  `masksToBounds`, `needsDisplayOnBoundsChange`; and the numbers of subviews and of sublayers. The
  class name of contents of another kind is not recorded.
- **When.** The layer row is recorded at three moments: at once after the last property is set, after
  `layoutIfNeeded()` and `layer.displayIfNeeded()`, and after a turn of the run loop. Once detached, and
  once in a shown window.
- **Samples** through `r.samples`, with the image view at (40, 16, 96, 80) in a plain 176×112 container
  whose background is clear, so that overflow shows; the points at the centers of the cells the model
  gives, at least 3 points from its edges, and outside the image. It draws with `render(in:)`, which may
  leave out what only the screen shows. Where a sample disagrees with the documentation (tint and
  highlight above all), one case is also recorded with `drawHierarchy(in:afterScreenUpdates:)` from a
  shown window.
- **Snapshots** through `r.snapshot`, with the image view inside a plain container.
- Animations are recorded as values and never by time: no probe waits for a frame.
- A color is recorded by its components, an image by identity with the one that was set.
- Inputs marked **alone** may end the process. Each goes in a probe of its own, and what is recorded is
  only whether the process ended.

## Questions addressed by the oracle

Creation and defaults
- Q1. Of `init(frame:)`, `init()`, `init(image:)` with A, with B, with nil, and of
  `init(image:highlightedImage:)` with (A, H), (H, A), (nil, H), (A, nil): `frame`, `bounds`, the two
  images, `isHighlighted`, `isUserInteractionEnabled`. This tells whether the size is that of the first
  image, of the highlighted one, or the larger on each axis, and whether it is in points.
- Q2. The defaults of a fresh view: `contentMode`, `isOpaque`, `layer.isOpaque`, `clipsToBounds`,
  `contentScaleFactor`, `backgroundColor`, `clearsContextBeforeDrawing`, the four content hugging and
  compression priorities, all animation members, and the layer row without an image. Is the view opaque, as a
  plain `UIView` is?
- Q3. Are the images that were set returned by identity? Is the image given to the initializer?

Sizes
- Q4. `intrinsicContentSize` with no image, with A, with B, with an image of fractional size (7×5 pixels at
  scale 2), with an empty `UIImage()`, with right orientation, with nonzero `alignmentRectInsets`; and after
  `image` is set back to nil. Is the empty case (-1, -1) or (0, 0), and do the insets or rounding count?
- Q5. `sizeThatFits(_:)` for the same images with proposals (0, 0), (10, 10), (1000, 1000), (-1, -1): always the
  image's size, or limited by the proposal? With no image: zero, the bounds, or the proposal? With the
  bounds at two sizes.
- Q6. Whether `sizeToFit()` sets the bounds to the answer of Q5, keeps the center or the origin of the
  frame, and what it does without an image.
- Q7. With A and H set, all three sizes at `isHighlighted` false and true, and with one of the two nil: does the
  size follow the image shown, or always `image`?
- Q8. The same sizes with `image` nil and `animationImages` [A, H], with `image` H and `animationImages`
  [A], and while animating. Does `contentMode` or `preferredSymbolConfiguration` change a size of A?
- Q9. Whether setting `image` leaves the frame as it is (D8): detached without constraints, and for an
  image of another size in an Auto Layout container with two edges pinned, after `layoutIfNeeded()`.

What the layer holds
- Q10. The layer row for A, B, T and N in `scaleToFill`, and with an image replaced and set back to nil. At
  which of the three moments do the contents appear, and is it the image's own `cgImage`?
- Q11. `contentsScale` with A and with B: the scale of the image, of the view or of the screen? Does setting
  `contentScaleFactor` to 1 and 2 before and after the image change it?
- Q12. The layer row for each of the thirteen content modes with A: does the gravity follow the table above?
  This domain has to be recorded whole. Set before the image, and after it.
- Q13. Samples for each of the thirteen modes with A, and for `scaleAspectFit`, `scaleAspectFill`, `center`,
  `topLeft` and `bottomRight` with B: does the drawing follow the working model? At a fractional
  destination coordinate, does filtering depend on the source image’s `shouldInterpolate`?
  When reducing an image, does filtering incorporate the full source footprint or only nearby pixels?
- Q14. The modes with an image larger than the view (A in a 16×8 view) and `clipsToBounds` false and true: is the
  overflow drawn?
- Q15. `contentMode` after the layer's gravity is set directly, and the gravity after the next change of
  image: which of the two wins?
- Q16. Whether a content mode changed after display, or a changed bounds size, replaces the contents or only
  the gravity (identity of the contents before and after).
- Q17. N in `scaleToFill`, `center` and `scaleAspectFit`, stretching and tiling: `contentsCenter` and the
  size of the contents, and samples of the nine cells in 96×80.
- Q18. A with each of the eight orientations in `scaleToFill`: do the contents have the stored
  pixels or pixels already turned (their width and height, and identity with `cgImage`)? Samples of the
  four corner cells, to compare with the displayed pixels of [UIImage](UIImage.md) D9.
- Q19. An image with `alignmentRectInsets` (4, 2, 4, 2) in `center` and `scaleToFill`: is it moved or resized?

Highlight
- Q20. With A and H: the layer row and samples at `isHighlighted` false, true and false again.
- Q21. With A alone and `isHighlighted` true: the samples of A. Are they A's colors, or changed as D6's default
  highlight would have it? With H alone and `isHighlighted` false: nothing?
- Q22. `isHighlighted` and `highlightedImage` set in either order give the same result? What happens
  when replacing or clearing a displayed highlighted image, or assigning the same highlight flag again?

Tint
- Q23. `tintColor` of a fresh view, inherited from a superview, set to red, and set back to nil: is nil ever read,
  as [tint] says, or the color of [Vtint]?
- Q24. T as `alwaysTemplate`, `automatic` and `alwaysOriginal`, with an own tint (51, 102, 204), an inherited one
  and a translucent one (alpha 0.5): samples of all eight cells. Does the template give tint times alpha?
- Q25. What the layer holds for the template: pixels already tinted, the image's own `cgImage`, or something else?
  Compare the row before and after the tint changes, detached and in a shown window.
- Q26. Does a changed tint, own or inherited, change the samples without setting the image again?
- Q27. `tintAdjustmentMode` `.dimmed` with a template and with an original image: samples.
- Q28. An image from `withTintColor(_:)` with mode original, and with mode template under another tint:
  which color shows?
- Q29. A template as `highlightedImage`, and a template in N's form with cap insets, under the tint.

Transparency
- Q30. T over a background color, with `alpha` 1 and 0.5, `isOpaque` true and false: samples with the view as a
  child. Is `alpha` ignored for the opaque view, as D16 says?
- Q31. `isOpaque` and `layer.isOpaque` before and after an opaque image, T and nil are set.

Animation properties as values
- Q32. `animationImages` and `highlightedAnimationImages`: set to [A, H, A], to [] and to nil. Count and identity
  read back; is [] kept apart from nil?
- Q33. `animationDuration` set to 2.5, 0, -1; `animationRepeatCount` to 3, 0, -1: what reads back? Is the
  duration still 0 after images are set, or 1/30 per image? NaN and infinity as the duration, **alone**.
- Q34. `isAnimating` before and after `startAnimating()` and after `stopAnimating()`: with two images, one, [],
  nil with a still image, and with only highlighted images while highlighted and not; detached, and in a
  shown window. Started twice; stopped without a start.
- Q35. Whether `image`, `animationImages`, `animationDuration`, `animationRepeatCount` or `isHighlighted` set while
  animating stops it, and whether removal from the window does (read at once, and after a run loop turn).
- Q36. With `image` A and `animationImages` [H]: samples and the layer row before the start, after it, and after the
  stop. Is A hidden as soon as the array is set (D7), or only while animating? `render(in:)` of an
  animating view shows the model values.
- Q37. An image of `animatedImage(with: [A, A], duration: 1)` by the initializer and by `image`: `isAnimating`,
  `image` by identity, `animationImages`, `animationDuration`, the sizes; the same with duration 0.

Structure
- Q38. Structural snapshots at 96×80 of an image view with A, with nil, with A and H highlighted, with a template
  and a tint, with rounded corners and clipping, and with a plain subview: has the image view children of its own?
- Q39. An image view in a shown window after the turn: does the snapshot or the number of subviews change?
- Q40. A subclass that overrides `draw(_:)` and counts its calls through display and layout: zero calls, as D14
  suggests? Is `draw(_:)` called once `setNeedsDisplay()` was?

## Oracle answers

All citations below name public goldens in `conformance/goldens/UIKit/UIImageView/`. The recorded
samples are premultiplied RGBA values.

Creation and defaults
- Q1. `initializer_images`: the explicit frame (3,4,19,21) is preserved. The default and nil-image
  initializers have zero bounds and frame. A and B both initialize to 32×16 points. The two-image
  initializer uses the ordinary image's size when present, otherwise the highlighted image's size
  (24×40 for nil,H). All start unhighlighted and with interaction disabled.
- Q2. `defaults`: mode 0, opaque view and layer, no clipping, scale 1, nil background, clears true,
  hugging priorities 250 and compression priorities 750 on both axes. Both arrays nil, duration and
  repeat zero, animating false. Layer contents nil, gravity resize, rect and center (0,0,1,1),
  scale 1, redraw and masks false, zero subviews and sublayers.
- Q3. `initializer_images`, `assigned_identity`: both image properties preserve identity on
  initialization, assignment and replacement, and read nil after clearing.
  `user_interaction_values` also shows interaction remains enabled across highlighting and clearing
  an image after explicitly enabling it.

Sizes
- Q4. `intrinsic_sizes`: nil and empty UIImage give (-1,-1); A and B give (32,16),
  F gives (3.5,2.5), right orientation (16,32), and alignment insets give (28,8).
  Clearing returns (-1,-1). Sizes are in points without rounding, subtracting alignment insets.
- Q5. `fitting_proposals`: both bounds sizes and all four proposals give identical results for each
  image; nil and empty UIImage give (0,0). A, B and the inset image all give (32,16),
  F (3.5,2.5), right orientation (16,32). Fitting uses image size without subtracting alignment
  insets, unlike Q4.
- Q6. `resize_to_fit`: preserves frame origin (12,18), changes 60×70 to 32×16 for A, 24×40
  for H, and zero for nil.
- Q7. `highlighted_sizes`: all three sizes follow A for (A,H) and (A,nil), and H for (nil,H),
  regardless of highlight flag. This qualifies D9: the displayed image need not determine the
  fitting size.
- Q8. `animation_sizes`: [A,H] with no still image and [A] with H both give intrinsic and fitting
  sizes 32×16 before and during animation. Frame stays zero and 24×40 respectively.
  `animation_size_selection`: sizes use the first image of a nonempty animationImages array,
  then the first image of a nonempty highlightedAnimationImages array, then the still image
  selection of Q7. This priority is unchanged by isHighlighted or starting and stopping.
  Reversing [A,H] to [H,A] changes the size from 32×16 to 24×40 in either array.
  Case 5, ordinary [] and highlighted [B] with B at scale 1, gives 64×32 even when
  unhighlighted. With both arrays empty and no still image, intrinsic is (-1,-1) and
  fitting is (0,0). The initial frame is unchanged throughout these cases.
  `mode_sizes`: all thirteen modes and the symbol configuration applied to A give 32×16.
- Q9. `resize_to_fit` shows image assignment leaves the frame unchanged.
  `constraints_resize`: leading and top pinned in a detached container, A replaced by H,
  frame remains (0,0,32,16) after layout.

Layer and placement
- Q10. `layer_contents`, `window_layer_replacement`: A, B, T and N appear immediately as their
  own CGImage (32×16, 64×32, 32×16, 32×32 respectively), unchanged on display and run-loop turn.
  Gravity resize, rect unit, scale 1 except B=2, opacity false, masks and redraw false, no
  children. N has center (0.25,0.25,0.5,0.5); other images have unit center. Clearing gives nil
  contents and opaque true, retaining N's center.
- Q11. `contents_scale`: setting view scale 1 before A or B yields layer scale 1 or 2 respectively.
  Setting view scale 2 afterwards yields 2 for both; clearing and reassigning restores image scale.
  `contents_scale_reversed`: setting view scale 2 on the empty view gives layer scale 2;
  assigning A changes it to 1 and assigning B gives 2. Setting view scale 1 afterwards
  gives layer scale 1 for both. Clearing and reassigning restores A's 1 and B's 2.
  All readings are unchanged after display and turn. `shown_window_layer` gives scale 2 for B
  in a window.
- Q12. `content_modes_layer` and the three `window_modes_*` goldens cover the full table above.
  Ordinary modes write their listed gravity and clear redraw. Mode 3 enables redraw and leaves
  gravity at resize on a fresh view or resizeAspectFill following mode 2 in a window.
  Contents remain the original CGImage; other layer fields remain as in Q10 for A.
- Q13. `mode_samples_0` through `mode_samples_12`, and `scaled_mode_samples_1`, `_2`, `_4`,
  `_9`, `_12`: all eight expected cell centers have their original colors and the outside
  points are clear. This supports the table's placement for the sampled rectangles, including
  redraw on a fresh view with resize gravity and B's point rather than pixel dimensions.
- Q14. `overflow_clipping`: for center, topLeft and bottomRight in the smaller view, the four
  tested image cells are visible without clipping; with clipping, only interior sampled cells
  survive. Aspect fill gives identical samples in both clipping states for equal image and
  view aspect ratios. `aspect_fill_square_overflow`: A in a 16×16 view draws overflow
  on both sides with clipping disabled. Enabling clipping clears the red and orange exterior
  samples while preserving the green and gray interior samples. Both farther exterior points
  remain clear in either state.
- Q15. `manual_gravity`: setting gravity topRight after center changes contentMode to raw 12
  (bottomRight); replacing A with H preserves topRight.
- Q16. `contents_identity_changes`: contents remain present and identical across the mode
  change and bounds change.
- Q17. `cap_samples_scaleToFill`, `cap_samples_center`, `cap_samples_scaleAspectFit`:
  for both resizing modes the contents are the original 32×32 CGImage. Stretch (raw 1)
  has center (0.265625,0.265625,0.46875,0.46875); tile (raw 0) has (0.25,0.25,0.5,0.5).
  The sampled colors are identical between resizing modes: all nine for fill, only the center
  for center, and the middle column for aspect fit.
- Q18. `orientation_up`, `orientation_down`, `orientation_left`, `orientation_right` and their
  four Mirrored variants: every layer contains the original 32×16 CGImage by identity. The
  displayed corner colors reflect the orientation. With R=red, Y=yellow, C=cyan, O=orange,
  top-left, top-right, bottom-left, bottom-right read respectively:
  up RYCO, down OCYR, left YORC, right CROY, upMirrored YROC, downMirrored CORY,
  leftMirrored RCYO, rightMirrored OYCR.
- Q19. `alignment_samples`: center samples hit the ordinary top-left and bottom-right colors
  with two clear outside points, and fill shows all eight colors and a clear outside point.
  Alignment insets do not change these sampled placements.

Highlight
- Q20. `highlight_switch`, `window_highlight_layer`: contents switch immediately A,H,A by
  CGImage identity and stay the same through display and turn; samples switch accordingly.
- Q21. `highlight_fallback`, `hierarchy_tint_highlight`: ordinary A's colors remain unchanged
  when highlighted without H, including hierarchy capture, contrary to D6's default-highlight
  claim. H alone while unhighlighted draws clear samples.
- Q22. `highlight_order`: flag first then assigning H leaves A's pixels; resetting the flag,
  assigning H then highlighting draws H. The order matters.

Tint
- Q23. `tint_inheritance`: fresh (0,0.533333,1,1), inherited green, own red, resetting nil
  yields inherited green. No nil reading, contrary to the nil default in D17.
- Q24. `tint_samples_alwaysTemplate`, `tint_samples_automatic`, `tint_samples_alwaysOriginal`:
  the template replaces RGB with tint and multiplies by image alpha and tint alpha (within
  8-bit quantization); automatic and original retain T's premultiplied colors.
- Q25. The tint sample layer rows and `shown_window_template` retain T's original CGImage
  by identity across tint changes, including all three shown-window readings for red and blue.
- Q26. `tint_samples_alwaysTemplate`: own (0.2,0.4,0.8,1), inherited red and translucent
  own tint change samples with no image reassignment. `hierarchy_tint_highlight` confirms blue
  template pixels with alpha 0,0.2,0.6,1 in the hierarchy renderer.
- Q27. The same three tint sample goldens: dimmed template with the translucent tint gives
  (0.164706,0.164706,0.164706,0.4) on originally opaque cells; original and automatic
  samples remain unchanged.
- Q28. `tinted_copy`: red tinted copy with original mode displays red, template under blue
  displays blue, preserving source alpha.
- Q29. `highlight_template`: highlighted T uses blue tint; `cap_template`: N template gives
  magenta samples and retains original CGImage and center (0.25,0.25,0.5,0.5).

Transparency
- Q30. `alpha_compositing_false`, `alpha_compositing_true`: both opacity states give the
  same samples. At alpha 1, transparent T cells show the white background; at alpha 0.5
  even opaque view samples are multiplied by about 0.502, contrary to D16.
- Q31. `opaque_state`: both view and layer start true, become false with A and T, and return
  true on nil.

Animation properties
- Q32. `values_animationImages`, `values_highlightedAnimationImages`: [A,H,A] retains all
  three identities, [] reads as count zero, nil reads as nil.
- Q33. `animation_duration_values`, `repeat_values`: 2.5,0,-1 duration and 3,0,-1 repeat
  read back unchanged; setting images does not change the duration. `duration_nan`,
  `duration_infinity` and `duration_negative_infinity` record NaN, positive infinity
  and negative infinity respectively, all successfully.
- Q34. `animation_start_stop`: two, one and empty arrays all read false,true,true,false
  across stop,start,start,stop. Nil array with still image stays false.
  `highlighted_animation`: highlighted-only array starts only when highlighted.
  `shown_window_animation`: starting also reports true in a shown window and after a turn.
  `window_animation_array_states`: all ten cases initially and after an initial stop read
  false. Cases 3 (both nil) and 4 (highlighted-only array, unhighlighted) stay false
  throughout. Cases 0–2 (ordinary two, one and empty arrays), 5–7 (highlighted two,
  one and empty arrays while highlighted), and 8–9 (both arrays present, highlighted)
  read true after start, after a turn and after a repeated start, then false after stop
  and the final turn. An empty highlighted array starts while highlighted.
- Q35. `animation_change_array`, `animation_change_duration`, `animation_change_repeat`,
  `animation_change_highlight`: each tested change stops animation.
  `animation_change_image`: replacing image leaves it running. `shown_window_animation`:
  removal from window does not stop it immediately or after a turn.
- Q36. `animation_model_pixels`: assigning [H] retains A's layer contents by identity before
  start, contrary to D4 and D7. While running the layer holds a 32×16 CGImage distinct from H's;
  after stop it is A's own CGImage again. All three model renders show A's colors.
- Q37. `animated_image_values`, `animated_image_in_window`: for duration 1 or 0, init or
  assignment, image identity is preserved, array nil, duration 0, isAnimating false.
  Intrinsic and fitting sizes 32×16, frame 32×16 on initialization and zero on assignment
  to a zero-frame view. In the shown window the contents are 32×16 and match the frame CGImage
  immediately and after a turn. `animated_distinct_frame_values`: animated UIImage
  created from A and T retains both frames and their CGImages by identity, in order.
  The UIImage duration is 1 for input 1 and 0.066667 for input 0. On both initialization
  and assignment, detached, shown and after a turn, the view retains the animated UIImage
  by identity, reads isAnimating false, both animation arrays nil, duration and repeat
  count zero. Intrinsic and fitting sizes stay 32×16, with frame size 32×16 for initialization
  and 96×80 for assignment to that frame. The view's property readings differ from the
  array assignment described in D21. Whether the animated UIImage plays on screen as D2
  describes is outside these observations of properties and model contents.

Structure
- Q38. `snapshot_ordinary`, `snapshot_empty`, `snapshot_highlight`, `snapshot_tinted`,
  `snapshot_rounded`, `snapshot_child`: image view class, frame (40,16,96,80), bounds
  (0,0,96,80), nil background, alpha and layer opacity 1, position (88,56), identity transform,
  visible, no implicit children. Tinted snapshot has red tint, rounded has radius 8,
  child snapshot has exactly the added UIView at (4,6,12,14).
- Q39. `shown_window_layer`: shown window at the turn retains zero subviews and sublayers,
  and the same structural snapshot as ordinary.
- Q40. `draw_override`: zero calls before and after explicit invalidation/display.

## Probe coverage

The compile probes check the declarations named by the inventory, using typed closures for the
properties and initializers and constrained functions for the symbol-effect overloads. The
behavior probes use independent images constructed from the byte patterns above. In H and N,
cell index `j` has opaque RGB components `(20 + 11*j, 230 - 9*j, 40 + 7*j)` in row-major order.
F is a 7×5 pixel image at scale 2 for fractional point sizes.

Public coverage includes initialization and identity; intrinsic and proposed sizes, size-to-fit,
constraint layout, and sizes across highlights and animation; all 13 content modes, layer contents
and drawn pixels; overflow, direct gravity changes, cap insets, orientation and alignment insets;
highlight selection and fallback, inherited and explicit tint, transparency; animation arrays,
duration and repeat count, starting and stopping and intervening property edits; and snapshots
and the drawing override. The layer observations use immediate, display and run-loop readings
for image replacement, mode changes and highlights, both detached and shown. The window probes
restore window visibility. The hierarchy capture additionally observes tint and highlight without
relying solely on the layer renderer.

The public compile and behavior goldens are committed for the simulator, including the
additional observations in Q8, Q11, Q14, Q33, Q34 and Q37. The target judge reported
144/160 PASS, with 12 FAIL and 4 TRAP, as detailed in the known-gaps memo.
Both dynamic range property compile probes pass with unimplemented accessors; neither
records a runtime range value.

Q11's scale observations use nonempty view bounds, reading the layer immediately, after layout
and display, and after a run-loop turn for each scale and image assignment in both scale orders.
Q37 includes a shown-window probe reading the image identity, animation arrays, duration,
running state and layer row for identical frames. The distinct-frame probe additionally verifies
the animated UIImage's frame identities and duration and reads the view's values detached,
shown and after a turn. Neither probe measures on-screen playback over time.

## Target bitmap slice

The implementation uses Q1–Q7 for initialization, identity and sizing, Q10–Q22 for
layer state and ordinary bitmap placement, Q31 for opacity, and Q40 for display
invalidation without calling the view's drawing override. The view's layer renders its
contents with the existing bitmap compositor. Resizable image metadata follows UIImage
U33 and the center and placement observations in Q17.

The image-view behavior of the inherited initializers, sizing, opacity, content mode,
scale and display methods lives in `UIView`. Its image-view paths use the observations
above, while the corresponding paths for other view types retain their existing status.
This keeps each public inherited declaration under its already-probed inventory entry.

### Additional oracle observations

- Q22, `highlight_replacement`: after selecting the first highlighted image, replacing or
  clearing `highlightedImage` leaves that same CGImage in the layer, immediately and after
  display. Repeating `isHighlighted = true` also leaves it there. All five center samples
  remain green; setting the flag false selects the ordinary red image. The existing
  implementation's highlight transition rule agrees with these observations.
- Q13, `fractional_filtering`: the 8×8 black and white bitmap is scaled to 19×19 points.
  At the nine sampled positions, for both values of `shouldInterpolate`, the gray component
  bytes are 0, 0, 0, 31, 192, 255, 255, 255, 255, with alpha 255. The boundary is at
  x=7.125. This agrees with the default context filtering staircase of LayerContents U22
  (`magnification_linear`), whose full black/white edge trace observes successive component
  levels 0, 15, 31, 63, 127, 128, 192, 224, 240, 255. The target uses a phase-quantized
  two-axis interpolation model, with symmetric weights derived from that trace. The
  precise phase boundaries between the recorded samples are an inference. The earlier
  clear target samples were caused by missing initial layer contents: the image property
  observer did not run during the convenience initializer. The corrected frame-and-image
  assignment probe passes; `contents_identity_changes` and `content_modes_layer` now
  also pass after explicitly publishing the initializer's image to the layer.

- Q13, `reduction_filtering`: a 32×32 opaque bitmap has a repeating white, black,
  black, black column pattern. At 8×8, with `shouldInterpolate` false, the six sampled
  gray bytes are all zero. At 11×11, the nine bytes are 240, 0, 0, 63, 127, 0, 0, 224, 15.
  These agree with nearby-pixel phase interpolation. With `shouldInterpolate` true,
  at 8×8 the bytes are 54, 64, 63, 63, 63, 68; at 11×11 they are 54, 60, 62, 69,
  69, 61, 60, 65, 74. Alpha is 255 in every sample. The different values even for
  identical interior source footprints show that a simple box average does not account
  for the reduction filter. The impulse observations below identify a more suitable model.

- Q13, `reduction_impulse_integral` and `reduction_impulse_fractional`: each records
  complete destination rows while sweeping a white column across all 32 source offsets,
  on a black opaque background. The output widths are 8 and 11. When the flag is false,
  the integral probe selects source columns 2, 6, 10, 14, 18, 22, 26 and 30, all at
  full intensity; the fractional probe agrees with the magnification phase staircase.
  With the flag true, the first destination column receives 156, 51, 36, 19, 4 from
  source columns 0 through 4 for width 8, and 168, 65, 30, 2 from columns 0 through 3
  for width 11. Other source columns give zero there. At width 8, destination column 1
  receives 12, 29, 46, 57, 55, 43, 26, 10 from columns 1 through 8. At width 11,
  destination column 5 receives 14, 48, 76, 80, 48, 14 from columns 13 through 18.
  The black background clips negative lobes, so these are observed nonnegative
  responses rather than a direct measurement of all signed coefficients. All alpha
  samples are 255.

  The shapes and symmetry of the two impulse sweeps support the following reduction
  model. For source length N and destination length M, align the first and last pixel
  centers and use scale s=(N−1)/(M−1). A destination index j has source center j*s.
  Use a two-lobe windowed sinc, sinc(t)*sinc(t/2), for t=(i−j*s)/s within |t|≤2;
  extend the source edge samples, normalize the signed weights to sum to one, and
  apply the separable filter to premultiplied components. The periodic input of
  `reduction_filtering` also constrains the negative contributions. The signed impulse
  observations below constrain the fixed-point coefficient model.

### Additional Q13 observations

- `reduction_mixed_alpha`: the two transposed 32×16/16×32 opaque inputs, scaled
  to 13×29/29×13, have identical corresponding RGBA samples on the oracle.
  The red values across each sampled row are 39, 57, 87, 43, 67, 85, 41, 75, 72,
  41, 94; the five green rows are 0, 31, 224, 255, 255. Blue follows the combined
  filtering. The black-baseline impulse sweeps did not expose the negative lobes.
  The earlier cumulative coefficient model predicted red 81 and 91 where the
  oracle records 85 and 94; the additional signed impulse observations distinguish
  rounding models that agree on the earlier black-baseline probes.
  The two alpha cases, reduced to 11×6, agree within the sample tolerance. The
  transparent-to-orange edge has oracle alpha 118 at column 4, and column 5 is
  opaque with green 84. The colored-band transition records premultiplied red 22,
  blue 212, and alpha 233 at column 6.

### Target cap boundary handling

Q17 observes cap placement and metadata for nonoverlapping integer source caps.
LayerContents U21's `nine_parts_pixel_zero_boundary_default` and `_none` establish
that a zero center on an interior pixel boundary spans one source pixel, half from
both adjoining cap intervals. The target expands the zero source center by half
of a pixel on either side, adjusts the corresponding destination caps, and maps
all destination pixels in one draw to avoid seams at the fractional boundaries.
For example, 16-pixel caps on a 32-pixel source have leading and trailing extents
of 15.5 pixels each, with the middle stretched between them. The nonempty-center
path also maps all destination pixels in a single draw, using the applicable
source interval and local device scale for filtering. Outer image coverage is
applied once, so fractional internal boundaries cannot introduce translucent
seams. For zero centers, compare the full device extent with the device-scaled
cap pixels plus the source center's pixels, rather than subtracting point-valued
caps from the destination extent. A small ULP allowance accounts for transform
and point-to-pixel arithmetic at natural size. Regression tests cover zero centers
at scale 3 with a natural-size axis and opaque nonempty centers in centered,
fractionally enlarged, and fractionally reduced destinations. For nonempty centers,
the full device extent is compared with the device-scaled caps plus the source
center before subtracting the caps. This avoids classifying a naturally sized
one- or two-pixel band as a reduction due to arithmetic roundoff. Regression tests
cover these narrow centers at natural height and scales 1 and 3. Overlapping, negative,
or fractional source-pixel caps, and reduction of a band in a zero-center image are
unsupported; Q48 covers zero centers at the outer source edge.

### Additional Q13 signed impulse observations

- `reduction_signed_8`, `reduction_signed_11` and `reduction_signed_13` record a
  baseline of 128 at every sampled output, with alpha 255. Replacing source column
  zero by white gives the first output bytes 206, 212 and 216 respectively, and
  gives 123 in the second output at each width. For width 13, at destination
  column 6, replacing source column 12 by white gives 124 and replacing it by
  black gives 132. Replacing column 16 gives 175 and 80 respectively. These signed
  responses show the negative lobes and the asymmetric largest coefficient at
  the center tie, which the opaque black-background sweeps could not distinguish.

  A fixed-point model supported by these observations quantizes the raw windowed
  sinc weights downward in units of 1/256, rounds their accumulated normalizer
  upward in units of 1/16, and rounds the normalized weights to integer multiples
  of 1/255. The difference from a sum of 255 coefficient units goes to the largest
  coefficient, choosing the later tap on a tie. This reproduces the signed impulse
  and periodic row observations within the sample tolerance. It conserves a uniform
  baseline and allows negative weights before the premultiplied color clamp. These
  are inferred fixed-point rules for the target, rather than a measurement of the
  simulator's internal arithmetic. The target judge passed all three signed sweeps,
  both earlier impulse probes, `reduction_filtering` and `reduction_mixed_alpha`.

### Tinting on the target

- A template takes the view's tint when it is drawn and the layer keeps the image's own
  CGImage (Q24–Q26, `tint_samples_alwaysTemplate`, `shown_window_template`). The tint
  replaces the color of each pixel, and its alpha multiplies the image's.
- An image from `withTintColor` keeps its CGImage and its tint ([UIImage](UIImage.md)
  U28–U32). An image view draws that tint, except for a template, which takes the view's
  tint instead (Q28, `tinted_copy`). This differs from what drawing the image gives
  ([UIImage](UIImage.md) U28).
- A dimmed tint is read as the gray of the color in gamma 2.2 gray, the conversion of
  `CoreGraphics/CGColor`, at four fifths of its alpha. `tint_samples_alwaysTemplate`
  records (0.2, 0.4, 0.8, 0.5) as premultiplied gray 42/255 at alpha 102/255, and Q41 six
  opaque colors.
- `tintAdjustmentMode` reads the inherited mode while automatic, and normal at the top
  [Vtint]. A change calls `tintColorDidChange()`.

### Animation on the target

- Q34–Q35, Q42–Q43: `startAnimating()` starts when the array for the highlight state is not nil,
  even when empty. Highlighted, that is `highlightedAnimationImages`, or the ordinary
  array when both highlighted properties are nil (D6). Setting either array, the duration
  or the repeat count, and a change of highlight, stop the animation; the highlighted array
  does so only while highlighted.
- Q36 (`animation_model_pixels`) contradicts D4 and D7 for the model layer: it keeps the
  still image before, during and after the animation, and `render(in:)` draws that.
  The target draws no frames. `drawHierarchy` and the session screenshot trap when a
  visible image view would be showing frames that differ from its layer.
- A finite repeat count ends the animation after that many durations on the run loop's
  timers [count] [run], or at a turn taken outside a window (Q44, Q50).
- Q37, Q45–Q46: an animated image keeps its frames, reports duration 1/30 per frame for
  a duration that is not positive, and otherwise reads as its first frame.

### Answers to Q41–Q48

- Q41, `dimmed_tint_components`, `dimmed_template_samples`: the dimmed tint of opaque red,
  green, blue, white, black and a mixed color is a gray at alpha 0.8, agreeing with the rule
  under "Tinting on the target".
- Q42, `animation_highlighted_still_fallback`: with `highlightedImage` set and only
  `animationImages`, starting reads true unhighlighted and false highlighted.
- Q43, `animation_change_highlighted_array`: setting `highlightedAnimationImages` stops a
  running animation only when the view is highlighted. `animation_reassign_same_value`:
  assigning the duration, repeat count or `animationImages` the value it has stops it;
  `highlightedAnimationImages = nil` and `isHighlighted = false`, unhighlighted, do not.
- Q44, `finite_repeat_once`, `finite_repeat_twice`: a view in a shown window still reads
  true before the total duration and false after it. A detached view reads true at once
  and false at the first later reading, before the total duration.
- Q45, `animated_differing_frames_properties`, `animated_differing_frames_layer`: `cgImage`,
  size, scale and rendering mode are the first frame's, and the view's layer holds the
  first frame's CGImage. Its `contentsScale` is 1 also when the first frame has scale 2.
- Q46: a duration that is negative or NaN reads as 1/30 per frame, an infinite one stays.
  An empty array gives nil. `withRenderingMode(_:)` changes the image's mode and keeps the
  frames, their modes and the duration.
- Q47, `reduction_one_pixel_columns`, `_short_sources`, `_rows`: an interpolated reduction
  of an axis to one destination pixel gives the average of all its source pixels.
- Q48, `cap_zero_center_outer_edge`, at natural and double size: a zero center at a leading
  edge repeats the edge pixel before the cap. At a trailing edge, stretch mode draws nothing
  after the cap. Tile mode, at all three sizes, leaves the source unscaled: an axis without
  caps repeats it, a leading cap starts at the origin, is cut by the far side and is followed
  by its edge pixel, and a trailing cap ends at the far side, or starts at the origin when
  the view is too small, after half a pixel of the near edge. The target draws these tiled
  cases and the stretched ones at natural and double size.
  The stretched rows at 5×4, and `cap_zero_center_reduced`, give complete rows and columns for
  zero centers drawn smaller than the source. No placement rule has been derived from them.

### Answers to Q49–Q52

- Q49, `animation_change_ordinary_while_highlighted`: assigning `animationImages` (another
  array, [] or nil) stops a running highlighted animation.
- Q50, `finite_repeat_window_entry`, `finite_repeat_window_removal`: a finite animation
  started detached and added to a window before the next turn still reads true after
  0.05 s. One removed from a window reads true at once and false after a turn.
- Q51, `animated_scale_replaces_still_scale`: assigning an animated image leaves
  `layer.contentsScale` as it was; a still image sets its own scale.
- Q52, `reduction_fractional_width_below_two`, `reduction_fractional_height_below_two`: the
  second pixel is partly covered, with alpha 15/255, 63/255 and 143/255 for extents 1.25,
  1.5 and 1.75. In the first pixel, source pixels 1–30 at 1.5 and 1.75 follow the
  reduction model with two destination pixels. The first and last source pixels do not,
  and the last one differs in sign between the black and gray baselines. No rule has
  been derived and the target traps.

### Not probed

- A resizable image with caps on an oriented image, and overlapping, negative or fractional
  source-pixel caps. The sampled rectangles of Q17 use an upright image and nonoverlapping caps.
