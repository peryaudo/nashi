<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/DrawRect

Spec memo for the drawing cycle of a `UIView` subclass that overrides `draw(_:)` (PROMPT.md §7.6
step 2, a baseline area: nothing under `Sources/`). Statements under "Documented behavior" are
own-words summaries of the cited pages. Every numbered question is "Unspecified: confirm with a
probe". The oracle has not run for this area yet, so this memo holds no oracle answer of its own.

## Sources

Read 2026-12-18, one page at a time, reference pages in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`.
`V` stands for `https://developer.apple.com/documentation/uikit/uiview`, `L` for
`https://developer.apple.com/documentation/quartzcore/calayer`, `A` for
`https://developer.apple.com/library/archive/documentation`.

| Tag | Page |
|---|---|
| [draw] | V/draw(_:) |
| [snd] | V/setneedsdisplay() |
| [sndR] | V/setneedsdisplay(_:) |
| [mode] | V/contentmode-swift.property |
| [modes] | V/contentmode-swift.enum, with the pages of its 13 cases and of `init(rawValue:)` |
| [opaque] | V/isopaque |
| [clears] | V/clearscontextbeforedrawing |
| [scale] | V/contentscalefactor |
| [ctx] | https://developer.apple.com/documentation/uikit/uigraphicsgetcurrentcontext() |
| [Ldisp] | L/display(), L/displayifneeded(), L/needsdisplay() |
| [Lsnd] | L/setneedsdisplay(), L/setneedsdisplay(_:) |
| [Ldraw] | L/draw(in:) |
| [Lcont] | L/contents |
| [Lscale] | L/contentsscale |
| [Lopaque] | L/isopaque |
| [Lgrav] | L/contentsgravity |
| [Lbc] | L/needsdisplayonboundschange |
| [render] | L/render(in:) |
| [flush] | https://developer.apple.com/documentation/quartzcore/catransaction/flush() |
| [bbox] | https://developer.apple.com/documentation/coregraphics/cgcontext/boundingboxofclippath |
| [Pwin] | A/WindowsViews/Conceptual/ViewPG_iPhoneOS/WindowsandViews/WindowsandViews.html (archived View Programming Guide for iOS) |
| [Pcreate] | A/WindowsViews/Conceptual/ViewPG_iPhoneOS/CreatingViews/CreatingViews.html (the same guide) |
| [G] | A/2DDrawing/Conceptual/DrawingPrintingiOS/GraphicsDrawingOverview/GraphicsDrawingOverview.html (archived Drawing and Printing Guide for iOS) |

[BC] is `docs/spec/CoreGraphics/BitmapContext.md`, [SCV] is `docs/spec/UIKit/SolidColorViews.md`.

## Scope

The entries of `api-docs/UIKit.json` with `"area": "UIKit/DrawRect"`: seven members of `UIView`
(`draw(_:)`, both `setNeedsDisplay`, `contentMode`, `isOpaque`, `clearsContextBeforeDrawing`,
`contentScaleFactor`) and the enumeration `UIView.ContentMode`, whole.

- The class `UIView` has its entry in `UIKit/UIView`. `UIGraphicsGetCurrentContext()` belongs to
  `UIKit/UIGraphicsImageRenderer`; `contents`, `contentsScale`, `contentsGravity` and the layer's
  `isOpaque` to `QuartzCore/LayerContents`; `render(in:)` and the layer's other members to
  `QuartzCore/CALayer`; `CGContext` to `CoreGraphics/BitmapContext`; `UIColor` to `UIKit/UIColor`.
  Probes use them without this area listing them.
- `displayIfNeeded()`, `needsDisplay()` and `needsDisplayOnBoundsChange` of `CALayer`, and
  `CATransaction.flush()`, are documented and public but have no entry yet. Probes may call them.
- Not in this area: `draw(_:for:)` (printing), the layer delegate methods, `layerClass` other than the
  default, OpenGL ES, trait and observation tracking inside `draw(_:)`, animation, image views, text,
  and pixels at an edge ([EdgeCoverage](../CoreGraphics/EdgeCoverage.md)).
- `SendableMetatype`, which [modes] lists, has no entry.
- Only [scale] states versions. For the other entries `availability` is empty, and tvOS, which [scale]
  names without a version, is left out of that one.

Compile probes: each entry names its probe in `compileProbe`. The five conformances share
`compile_conformances_ContentMode`. The override of `draw(_:)` in a subclass is part of
`compile_UIView_draw`.

## Documented behavior

When it is called
- D1. `draw(_:)` is called when the view is first displayed, and when part of its visible area was
  invalidated. App code does not call it directly. [draw]
- D2. `setNeedsDisplay()` marks the whole bounds, `setNeedsDisplay(_:)` adds a rectangle, in the view's
  coordinates, to a list of invalid rectangles. Both return at once; drawing happens in the next drawing
  cycle, together for all invalidated views. [snd] [sndR] That is at the end of the current run loop turn. [Pwin]
- D3. The drawn content is kept as a bitmap and reused. A change of geometry alone typically does not
  draw again; the bitmap is placed by `contentMode`. [snd] [mode] [Pwin]
- D4. With `contentMode` `.redraw`, a change of the bounds invalidates the view as `setNeedsDisplay()`
  does. [modes]
- D5. The content mode applies when the width or height of the frame or bounds changes, and when a
  transform that scales is assigned. [Pwin]
- D6. The default implementation draws nothing, and a direct subclass of `UIView` need not call it. [draw]
- D7. At the layer: `displayIfNeeded()` updates a layer that is marked; `display()` makes a new backing
  store and has `draw(in:)` fill it, unless the delegate takes over. [Ldisp] Marking a layer discards its
  present contents, according to [Lsnd].

The rectangle
- D8. It is the part of the bounds to update: typically all visible bounds the first time, possibly a part
  later. [draw] [G]
- D9. Drawing should stay inside it, and an opaque view must fill it with opaque content. [draw]

The context
- D10. Before the call UIKit pushes a context, which is then the current one; otherwise there is none by
  default. [ctx] It is valid only for that call, and another call may get another one. [draw] [Pcreate]
- D11. Its transform puts the origin of the coordinates at the origin of the view's bounds [draw], x to the
  right and y downward, and includes the view's scale factor [G]. The clip matches the visible bounds
  [Pcreate]. A layer says only that the context may be clipped, to protect content that is still valid [Ldraw].

The properties

| Property | Type | Default | Page |
|---|---|---|---|
| `contentMode` | `UIView.ContentMode` | `.scaleToFill` | [mode] |
| `isOpaque` | `Bool` | true | [opaque] |
| `clearsContextBeforeDrawing` | `Bool` | true | [clears] |
| `contentScaleFactor` | `CGFloat` | that of the screen that shows the view | [scale] |

- D12. `isOpaque` is a hint. True promises content of alpha 1 over the whole bounds; a view that breaks the
  promise has unpredictable results. It matters only to views that draw. [opaque] An opaque layer has a
  backing store without an alpha channel; for a layer the default is false. [Lopaque]
- D13. With `clearsContextBeforeDrawing` true the buffer is cleared to transparent black before the call
  [clears]; [Pcreate] says this of the area to update. With false the view must paint that area itself. An
  opaque view that clears should have a background color, or errors in the drawing may occur. [clears]
- D14. `contentScaleFactor` is pixels per point of the bitmap: at 2.0, a view of 50×50 points has 100×100
  pixels. A view with its own `draw(_:)` in a window draws at the screen's resolution. [scale] The layer's
  `contentsScale` means the same; by itself it is 1, and a view sets that of its layer. [Lscale]

The content modes [modes]. The content size is the size in points at which the bitmap was drawn.
- `scaleToFill` stretches each axis to the bounds. `scaleAspectFit` keeps proportions and fits inside, the rest
  being transparent. `scaleAspectFill` keeps proportions and fills, so that a part may be cut off.
- `redraw` is D4.
- `center`, `top`, `bottom`, `left`, `right`, `topLeft`, `topRight`, `bottomLeft`, `bottomRight` place the content
  at that place of the bounds, centered on the axis the name leaves open. The pages of `left` and `right` do not
  say how it lies vertically, and only that of `center` says that proportions are kept.
- The enumeration has the raw type `Int`. No page gives a raw value.

## Working model

A hypothesis to choose samples by, not a requirement. With content size (w, h) and new bounds size (W, H),
a point (x, y) of the content is shown at `bounds.origin + (ox + sx x, oy + sy y)`:

| Mode | sx, sy | ox, oy |
|---|---|---|
| `scaleToFill` | W/w, H/h | 0, 0 |
| `scaleAspectFit` | both min(W/w, H/h) | (W - s w)/2, (H - s h)/2 |
| `scaleAspectFill` | both max(W/w, H/h) | the same |
| the nine places | 1, 1 | 0, (W - w)/2 or W - w; 0, (H - h)/2 or H - h |

## Questions posed to the oracle

Unspecified: confirm with a probe, all of them. "Cycle" is a way to make drawing happen, see
"How the probes record". "Log" is the list of calls of `draw(_:)`, each with its rectangle.

Values
- Q1. The defaults of the four properties, read from a plain `UIView` and from a subclass that draws, in no
  window; `layer.isOpaque`, `layer.contentsScale`, `layer.contentsGravity` and
  `layer.needsDisplayOnBoundsChange` beside them. Is `contentScaleFactor` then 1, the scale of the screen,
  or another number? The layer's own default for `isOpaque` is the opposite of the view's.
- Q2. The raw value of each of the 13 cases. No rule generates them, so the domain is recorded whole (R68).
- Q3. `ContentMode(rawValue:)` for -1, 13 and 100: nil, or a value; if a value, its `rawValue`.
- Q4. Which property of the view changes which of the layer, in both directions: for each content mode the
  layer's `contentsGravity` and `needsDisplayOnBoundsChange`; both values of `isOpaque`; a scale of 1, 2 and 3. Then set
  the layer's value and read the view's. The reverse gravity mapping probes cover all twelve
  gravities used by the modes with the bounds-change flag false, and read the mode again
  after setting and clearing the flag separately.
- Q5. Does setting `backgroundColor` to an opaque color, a translucent one, `.clear` or nil change `isOpaque` of the
  view or of the layer?
- Q6. `contentScaleFactor` set to 0, to -1, to 0.5 and to 1.5: the value read back, the layer's value, and the
  transform and log of the next cycle. One value for each probe.

When `draw(_:)` is called
- Q7. A new view in no window: is it marked before anything is done (`layer.needsDisplay()`), and for which of
  `init()`, `init(frame:)` with zero size, and `init(frame:)` with a size? The same for a plain `UIView`.
- Q8. Which of these make a first call, and how many: `layoutIfNeeded()`, `layer.displayIfNeeded()` on the view, on its
  superview, `layer.render(in:)`, one run loop turn, `CATransaction.flush()`; for a view in no window, in a
  hidden window, and in a shown one.
- Q9. What `render(in:)` does with a view that was never displayed: no drawing; a call that fills the backing
  store (`layer.contents` is not nil afterwards, the mark is gone); or a call that draws straight into the given context
  (still marked, `contents` nil). What does a second `render(in:)` do? The transform at entry (Q22) also tells them apart.
- Q10. A second cycle with nothing marked: no call.
- Q11. `setNeedsDisplay()` once, and three times, before one cycle: the log. Nothing in the log until the cycle.
- Q12. Is `layer.contents` nil before the first cycle, between `setNeedsDisplay()` and the cycle ([Lsnd] says
  the content goes), and after it? Is it nil after a cycle for a plain `UIView`, with and without a mark?
- Q13. Is `draw(_:)` called for: zero width, zero height and zero size; `isHidden`; `alpha` 0; a hidden
  superview; a position wholly outside a clipping superview? If not, is it called after that condition ends, with no
  new mark?
- Q14. After a first cycle, which of these alone make a further call: adding to a superview, removing and adding
  again, moving into a window; setting `backgroundColor`, `alpha`, `tintColor`, `isHidden` and back,
  `isOpaque`, `clearsContextBeforeDrawing`, `contentMode`, `contentScaleFactor` (a new value, the same value)?
  One property for each probe.
- Q15. `setNeedsDisplay()` from inside `draw(_:)`, done only in the first call: is the view marked afterwards,
  and does the next cycle call again? The probe sets a limit of calls, so that it ends in either case.
- Q16. Order of the calls for a marked parent, two children and a grandchild in one cycle. For `render(in:)` and
  for a shown window separately.
- Q17. `draw(_:)` called directly, outside any cycle: the current context inside is nil. `super.draw(rect)` from
  the override: no change of samples.

Change of bounds
- Q18. For each of the 13 modes, after a first cycle at 60×40, separately: a new size of 90×80; a new bounds origin
  with the same size; a new `center` only; the same `bounds` assigned again. The log after one more cycle, and
  `layer.needsDisplay()` before it. D4 expects a call for `.redraw` at the new size; whether the origin
  alone counts as a change of the bounds is not said, nor is the rectangle.
- Q19. As Q18, with size changed through `frame`, and with a transform of scale 2 (D5), for `.redraw` and `.scaleToFill`.
- Q20. A size changed twice before the first cycle, and changed and changed back after it, for `.redraw`.
- Q21. `setNeedsDisplay()` together with a new size, for `.scaleToFill` and `.topLeft`: one call with the new bounds.

The rectangle and the context
- Q22. At the first call, for bounds (0, 0, 60, 40) and for (11, 7, 60, 40), at scale 1, 2 and 3: `rect`,
  `ctm`, `boundingBoxOfClipPath`, `width`, `height` and `bitsPerPixel` of the context. Is the rectangle the bounds, with
  their origin? Is the vertical factor of the transform negative (bitmap rows upward) or positive? Beware that
  the context is documented only as a `CGContext`, so the bitmap numbers may be 0.
- Q23. A view larger than its clipping superview, and one half outside it: is the rectangle "visible bounds" in
  the sense of what can be seen, or the whole bounds?
- Q24. `setNeedsDisplay(_:)` after a first cycle, bounds (0, 0, 60, 40): `rect` and the clip for (10, 5, 20, 10). Is it that
  rectangle or the whole bounds? Does a probe's fill of the whole bounds then change pixels outside it?
- Q25. Two rectangles before one cycle: disjoint, (5, 5, 10, 10) and (40, 20, 10, 10); overlapping; one in the
  other; equal. One call with the union rectangle, one call with the whole bounds, or two calls; and does the
  clip exclude the space between them (a fill of the bounds, sampled at (25, 18))?
- Q26. A rectangle and then `setNeedsDisplay()`, and the other order.
- Q27. A rectangle partly outside the bounds (-10, -10, 30, 30), wholly outside (100, 100, 10, 10), of zero size, with
  negative width and height (30, 15, -20, -10), `.null`, and `.infinite`: marked or not, the log. One for each probe.
- Q28. A fractional rectangle (10.3, 5.3, 20.2, 10.2) at scale 1 and 2: given as it is, or extended to whole points or
  pixels?
- Q29. A partial rectangle before the first cycle: is the first rectangle still the whole bounds?
- Q30. A partial rectangle with a bounds origin of (11, 7), and one combined with a new size under
  `.scaleToFill`.
- Q31. The current context before the cycle, inside the call, in a function called from it, and after the cycle: nil or
  not, and inside, the same object twice.
- Q32. The state of the context at entry, which has few getters. By sampling: a fill with no color set, and a
  stroke of width 10 with no color set; a fill of color alpha 1, which shows the context's alpha and blend mode.
  By value: `isPathEmpty`.
- Q33. Does state left by one call reach the next: fill color, a translation, a clip, a path? The second call
  records what it finds at entry and then draws.

`isOpaque`, `clearsContextBeforeDrawing`, background
- Q34. A view that draws one opaque square and leaves the rest, over a green sibling, for both values of `isOpaque` and a
  background of nil, opaque red, and red of alpha 0.5: the pixel beside the square. With the default opacity true
  and no background, is it transparent, black, or something else? D12 calls this unpredictable, see the note below.
- Q35. The same with `context.clear(_:)` over part of the bounds inside `draw(_:)`: is the hole transparent, black, or
  does the background show? This tells whether the background is painted into the bitmap or behind it.
- Q36. Does a translucent fill over an opaque background blend with the background's color?
- Q37. A second whole draw that paints a smaller square than the first, for both values of `clearsContextBeforeDrawing`
  and of `isOpaque`: is the first square gone where the second call does not paint?
- Q38. A partial redraw after which the call paints nothing: inside the rectangle, and outside it, are the old pixels kept?
  For both values of `clearsContextBeforeDrawing`.
- Q39. Background color changed after the first cycle without a mark: does the sample show the new color around the
  drawn content, and did Q14 log a call?

The result at points
- Q40. A drawing of four unequal rectangles in different colors: position and orientation, at scale 1, 2 and 3, with
  bounds origin (0, 0) and (11, 7).
- Q41. The same content drawn at 60×40 and shown at 90×80, 30×20, 90×20 and 30×80 without a new draw, for each
  mode except `.redraw`: the samples against the working model, with the content outside the bounds
  visible or not, for `clipsToBounds` false and true. Run it at scale 1 and 2: a content placed by pixels instead of points
  moves with the scale.
- Q42. The same for `.redraw`: the new drawing at the new size.
- Q43. Order of layers: background, drawn content, subviews. A subview over the drawing, with `alpha` 0.5 on the view, as a
  group ([SCV] U1).
- Q44. `cornerRadius` 12 on a view that fills its bounds in `draw(_:)`: is the drawing cut without `clipsToBounds`, and
  with it? At interior points as in [SCV].
- Q45. Drawing outside the bounds in `draw(_:)`: nothing appears there, also with `clipsToBounds` false.
- Q46. `contentScaleFactor` changed after the first cycle without a mark: does Q14 log a call, and do samples stay in place?

## How the probes record

1. Subclass `UIView` in the probe with stored properties that have initial values, so that both initializers are
   inherited: a list for the log, a limit of calls and a closure for the drawing. Such a class is private to the
   probe, so record values with `r.record`; a structural snapshot adds nothing here.
2. Record each call as an entry of one array in order, never through a key made per call. Copy rectangles and
   the transform into plain numbers (PROMPT.md §7.3, 1e-6), not `.geometry`: a tolerance of one pixel would hide
   Q28. Null and infinite rectangles are recorded with the default kind.
3. Never keep the context after the call. Record facts about it, and identity only as a comparison made inside the call.
4. The cycle for views in no window is `layer.displayIfNeeded()` on each view. Q8 and Q9 decide whether it
   draws; until then each probe records the log length after its cycle, so that a cycle that did nothing is
   seen in the golden and not read as an answer. A control records one drawing that is known to have
   happened, by its sample.
5. `r.samples` sets the frame, lays out, and calls `render(in:)` (ProbeKit's README), which may itself call
   `draw(_:)`. Give it the size the view already has, record the log before and after it, and for content modes
   give the view its new size before the call. Its bitmap has one pixel per point whatever the view's scale is.
6. Set `contentScaleFactor`, `isOpaque`, `backgroundColor` and `contentMode` explicitly in every probe that is not about
   their defaults. The default scale may be that of the pinned device; only Q1 depends on it.
7. A probe that needs the real cycle makes its own `UIWindow(frame:)` with an explicit frame, shows it with
   `isHidden = false`, never makes it key, and hides it at the end. For a shown window the run-loop
   probe waits for the first call using `ProbeRunLoop.run(until:timeout:)` with a 0.5-second bound.
   A fixed number of nonwaiting passes depends on which work is ready and does not establish
   whether drawing occurs. The hierarchy-order probe uses `CATransaction.flush()` to request
   the drawing cycle explicitly. Record what was called, never after how many turns or how long. A window without a scene may not be shown: if the first golden says
   so, its questions go to "Not probed".
8. Sizes stay at or below 200 points and scales at or below 3.
9. Sample pixel centers at least 2 points from every edge of the content, the original and the scaled one, under
   each answer the probe is to tell apart. Scaling a bitmap blurs its edges, so under a scale
   keep a distance of 2 points times the factor, and use flat areas of at least 12 points at the content size.
10. Colors differ by more than 4/255 in some component between the possible answers, have unequal components, and the
    layout has no symmetry.
11. Make a second call visible by drawing another color in it, so that old and new pixels differ.
12. Q27 with `.null` and `.infinite`, Q6 with 0 and -1, and Q17 are each alone in a probe, since the process
    may end. If it does, the memo records only that, the input, and the probes around it (R66).

**On "unpredictable".** D12 and D13 give no contract for an opaque view that leaves pixels unpainted or has no
background. A golden there records what the pinned simulator does. A probe of Q34, Q35, Q37 and Q38 on an opaque view
draws its first content over the whole bounds, or says in its key that memory was never painted; one whose
result differs between two runs is not a fact to match and moves to "Not probed".

## Not probed

Nothing here has an answer.

- Other screens than the pinned device's. Input that would settle it: Q1 and Q22 in a shown window on a device of
  another scale.
- Very large bounds, for which a layer may not use one bitmap. Input: the log for a view of 5,000 by 5,000 points,
  within a memory limit.
- NaN and infinity as `contentScaleFactor`. Input: one value for each probe, then one cycle.
- An unbalanced `saveGState()` or `restoreGState()` left by `draw(_:)`. Input: each alone, then a second cycle.
- Wide color and extended range content of the backing store. Input: a fill with a color
  outside sRGB, read from a bitmap that can hold it.

## Probe coverage

The public probes exercise property defaults and layer mappings, the complete content-mode
raw-value domain, drawing triggers, invalidation rectangles, bounds and frame changes,
context entry and state across calls, opacity and clearing, and sampled rendering.
The holdout set samples the public behaviors of geometry changes and content placement,
context entry and lifetime, drawing triggers, visibility, invalidation, repainting,
background and opacity interactions, composition, clipping, and scale changes with
different inputs. The protected sources are under `conformance/holdout/`.
Oracle confirmation is pending.
