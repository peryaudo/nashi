<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/DrawRect

Spec memo for the drawing cycle of a `UIView` subclass that overrides `draw(_:)`. Statements under "Documented behavior" are
own-words summaries of the cited pages. The oracle answers below cite the public goldens committed for this baseline.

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

This area specifies the drawing behavior of seven members of `UIView`
(`draw(_:)`, both `setNeedsDisplay`, `contentMode`, `isOpaque`, `clearsContextBeforeDrawing`,
`contentScaleFactor`) and the complete `UIView.ContentMode` enumeration.
In `api-docs/UIKit.json`, the class, these seven members, the enumeration,
its thirteen cases, `init(rawValue:)` and its six conformances are inventoried
under `UIKit/UIView`. The sole entry assigned to `UIKit/DrawRect` is
`UIView.ContentMode.rawValue`, the `RawRepresentable` requirement.

- The probes use `UIGraphicsGetCurrentContext()` (drawing-context behavior in
  `UIKit/UIGraphicsImageRenderer`); `contents`, `contentsScale`, `contentsGravity`,
  `isOpaque`, `render(in:)`, `displayIfNeeded()`, `needsDisplay()` and
  `needsDisplayOnBoundsChange` are inventoried in `QuartzCore/CALayer`.
  `CGContext` drawing belongs to `CoreGraphics/BitmapContext` and color
  to `UIKit/UIColor`.
- `UIGraphicsGetCurrentContext()` and `CATransaction.flush()` are documented public
  APIs used by the probes and do not yet have entries in their module inventories.
- Not in this area: `draw(_:for:)` (printing), the layer delegate methods, `layerClass` other than the
  default, OpenGL ES, trait and observation tracking inside `draw(_:)`, animation, image views, text,
  and pixels at an edge ([EdgeCoverage](../CoreGraphics/EdgeCoverage.md)).
- `UIView.ContentMode:SendableMetatype`, which [modes] lists, has an entry
  under `UIKit/UIView` alongside BitwiseCopyable, Equatable, Hashable,
  RawRepresentable and Sendable.
- Only [scale] states versions. For the other entries `availability` is empty, and tvOS, which [scale]
  names without a version, is left out of that one.

Compile probes: the rawValue entry names `UIKit/DrawRect/compile_ContentMode_rawValue`.
The other declarations name their compile probes under `UIKit/UIView`, with
the six conformances sharing `UIKit/UIView/compile_conformances_UIView_ContentMode`.
The remaining compile probes in `UIKit/DrawRect` are additional checks of the
drawing surface. These include the five-conformance check
`compile_conformances_ContentMode` and the subclass override in `compile_UIView_draw`.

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

## Oracle answers

The citations below are public probe IDs relative to `UIKit/DrawRect`; each refers to
the corresponding JSON in `conformance/goldens/UIKit/DrawRect/`. A suffix pattern
refers to all matching public goldens from this area. The compile goldens also
confirm the declarations and conformances listed above.

### Values

- Q1. Both plain and drawing views have mode 0, opaque and clears true, layer opaque
  true, gravity resize and bounds-change false. Detached plain view and layer scale
  are 1; the drawing subclass and its layer are 3 on the pinned screen
  (`defaults_plain`, `defaults_subclass`). D14's screen-scale default is thus
  conditional on the view, even when detached.
- Q2–Q3. The complete named-case table below follows `mode_raw_values`. All named
  cases round-trip. Raw values -1, 13 and 100 also round-trip as values
  (`mode_invalid_minus_1`, `mode_invalid_13`, `mode_invalid_100`).
  Assigning any of those three unnamed values after displaying a view in
  scaleToFill reads back mode 0, leaves gravity resize and bounds-change false,
  and neither marks nor adds a draw call in the next cycle
  (`mode_assign_invalid_minus_1`, `mode_assign_invalid_13`,
  `mode_assign_invalid_100`).

| Mode | Raw value | Gravity set by view | Bounds-change flag |
|---|---:|---|---|
| scaleToFill | 0 | resize | false |
| scaleAspectFit | 1 | resizeAspect | false |
| scaleAspectFill | 2 | resizeAspectFill | false |
| redraw | 3 | resize | true |
| center | 4 | center | false |
| top | 5 | bottom | false |
| bottom | 6 | top | false |
| left | 7 | left | false |
| right | 8 | right | false |
| topLeft | 9 | bottomLeft | false |
| topRight | 10 | bottomRight | false |
| bottomLeft | 11 | topLeft | false |
| bottomRight | 12 | topRight | false |

- Q4. The table's gravity and flag are from `layer_mapping_*`. Reading the mode
  after changing the layer derives it from the gravity with the vertical names
  reversed as in the table, unless the layer's bounds-change flag is true, in
  which case it reads redraw (3) regardless of gravity. Clearing the flag restores
  the mode corresponding to the unchanged gravity (`gravity_mapping_*`).
  Setting view opacity sets layer opacity, but reversing layer opacity leaves
  view opacity unchanged (`opacity_mapping_false`, `opacity_mapping_true`).
  Setting the view scale sets the layer scale; setting layer scale directly to
  1.5 changes the view's scale reading to 1.5 (`scale_mapping_1`, `scale_mapping_2`,
  `scale_mapping_3`).
- Q5. With view opacity true, nil or solid background leaves layer opacity true;
  clear or translucent background makes the layer nonopaque while view opacity
  remains true (`background_opacity_*`).
- Q6. Zero resets both scales to 3 and draws at 3; -1 stores -1 in both and no
  drawing occurs in the cycle. 0.5 and 1.5 are stored and used in the transform
  (`scale_zero`, `scale_negative`, `scale_half`, `scale_fraction`).
  NaN, positive infinity and negative infinity are each stored in both view
  and layer, with the display mark true before displayIfNeeded. The process
  survives that cycle with no draw call or context (`scale_nan`,
  `scale_positive_infinity`, `scale_negative_infinity`).

### Drawing cycle

- Q7. The drawing subclass starts marked and the plain view starts unmarked for
  default, zero-frame and sized initializers (`initial_mark_*`).
- Q8. For the tested detached and hidden-window views, calling the view layer's
  displayIfNeeded or render(in:) gives one first call; layout, parent display,
  flush and run-loop turn give none. In the shown window, flush and waiting for
  drawing on the run loop also give one call. All before logs are empty. The window
  cases draw at scale 3 and detached at scale 1 (`first_detached_*`,
  `first_hidden_window_*`, `first_shown_window_*`).
- Q9. First render gives one call, leaves contents nonnil and clears the mark;
  second render adds no call (`render_twice`).
- Q10–Q11. Unmarked subsequent display adds no call; one or three whole-view
  invalidations mark immediately without drawing, coalescing into one further
  full-bounds call (`unchanged_cycle`, `invalidate_whole_1`, `invalidate_whole_3`).
- Q12. Contents starts nil, becomes nonnil after display, remains nonnil when
  invalidated and after redisplay. This contradicts D7's account of [Lsnd] for
  the view's backing layer. Plain view contents stays nil after display with
  and without invalidation (`contents_lifecycle`, `plain_contents_lifecycle`).
- Q13. Zero width, height or both produce no call even after the size is restored
  and displayIfNeeded is called again. Hidden view, zero alpha, hidden parent
  and wholly outside a clipping parent each draw once on direct display and
  do not draw again after the condition is removed (`visibility_*`).
- Q14. Background change, scale change 1 to 2, and moving into a window (scale
  changes to 3) mark and produce one further call. Attach, reattach, alpha, tint,
  hide/unhide, opacity, clears, mode, and same scale do not mark or add a call
  in the tested mutations (`mutation_*`).
- Q15. Invalidating once inside the first call leaves the mark false afterward
  and the next display adds no call (`invalidate_during_call`).
- Q16. With parent 0, children 1 and 2, grandchild 3 of 1, the recorded paint order
  is [0,0,1,3,2] for render and [0,2,1,3] for window flush
  (`hierarchy_order_render`, `hierarchy_order_window_flush`).
- Q17. Direct draw records a call with no current context; super.draw leaves the
  sampled magenta fill unchanged (`direct_call`, `super_drawing`).

### Geometry

- Q18. For all thirteen modes only redraw marks on bounds size or origin change,
  and its second call uses the full new bounds. Center-only and same-bounds
  assignments leave every mode unmarked (`geometry_*_size`,
  `geometry_*_origin`, `geometry_*_center`, `geometry_*_same`).
- Q19. Frame size change marks redraw only; a scale-2 transform alone marks
  neither redraw nor scaleToFill (`geometry_redraw_frame`,
  `geometry_scaleToFill_frame`, `geometry_redraw_transform`,
  `geometry_scaleToFill_transform`). D5 does not imply a redraw on transform.
- Q20. Two size changes before initial display give one call at final size.
  Changing size and back under redraw still marks and draws at original size
  (`resize_before_first`, `resize_back`).
- Q21. Whole invalidation plus size change produces one further call with new
  bounds under scaleToFill or topLeft (`resize_and_mark_*`).

### Rectangle and context

- Q22. At scales s = 1, 2, 3 for bounds (x,y,w,h) of the tested sizes and origins,
  rect and clip both equal bounds; CTM is (s,0,0,-s,-s*x,s*(h+y)). Context
  width, height and bitsPerPixel read zero (`entry_*_zero`, `entry_*_offset`).
- Q23. A clipping ancestor, including one hiding half the view, does not reduce
  the draw rectangle or clip (`clipped_rect_large`, `clipped_rect_half`).
  D8 and D11's visible-area description is narrower than observed here.
- Q24–Q26. One partial rectangle, two disjoint, overlapping, contained or equal
  rectangles, and whole plus partial in either order all mark and coalesce to
  one additional full-bounds call with full clip; all interior samples including
  those outside the requested union are blue. This differs from D2 and D8's
  partial invalidation description (`partial_single`, `partial_pair_*`,
  `partial_whole_first`, `partial_whole_last`).
- Q27–Q28. Partly or wholly outside, zero-size, negative extents, null, infinite,
  and fractional rectangles at scales 1 and 2 all mark and produce a whole-bounds
  call. No trap occurred in these cases (`dirty_*`).
- Q29–Q30. Partial before first call gives full bounds; partial with offset bounds
  keeps the entire offset rectangle; partial plus resize gives the new full bounds
  (`partial_before_first`, `partial_offset`, `partial_resize`).
- Q31. Context absent before and after, present inside and same object when
  read twice (`context_lifetime`).
- Q32. Path empty at entry, default fill and stroke black, explicit opaque orange
  yields opaque orange (consistent with alpha 1)
  (`entry_paint_state`). The half-alpha fill over an opaque contrasting
  fill gives (0.45098, 0.298039, 0.501961, 1) in the overlap, and
  (0.05098, 0.2, 0.45098, 0.501961) over the initially clear area.
  These samples establish normal (source-over) blending (`entry_blend_mode`).
- Q33. Second call resets path, CTM, clip and fill to their entry values even if
  the first changes them (`context_state_next_call`).

### Opacity, clearing, background

The opaque/unpainted answers below describe the pinned simulator's samples;
D12 and D13 expressly permit unpredictable results in these cases.

- Q34. Outside the opaque square, with nil background the nonopaque view shows
  the green parent and opaque view black. With solid red both show red, with
  translucent red both show the blend over green (`opacity_square_*`).
- Q35. The cleared hole shows green for nil/nonopaque and translucent background
  with either opacity, black for nil/opaque and solid background with either
  opacity. Thus the solid background does not show through a cleared hole
  (`opacity_clear_*`).
- Q36. The translucent fill blends over the opaque background, giving
  (0.54902,0.14902,0.45098,1) at the three covered sample points
  (`translucent_over_background`).
- Q37. All four cases draw twice, with the second smaller blue square. In
  `repaint_smaller_true_false` the outside samples show green parent, in
  `repaint_smaller_true_true` and `repaint_smaller_false_true` they retain
  the first magenta fill, and in `repaint_smaller_false_false` they are blue.
  The last observation differs from simply retaining the previous bitmap
  outside the second square. These answers describe a uniform first drawing
  and a second fill at the origin, with no intervening sample render.
  With a four-patch first drawing, an intervening sample render and an offset
  second fill, all four opacity and clearing combinations draw twice. The
  interior of the second fill is blue, and every sampled original patch
  outside it shows the green parent when nonopaque or black when opaque,
  with either clearing setting (the four `repaint_pattern_<clears>_<opaque>`
  probes). For a uniform first drawing with both clearing and opacity false,
  the matched origin and offset fill pairs establish the effect of the
  intervening sample render. Without it, every interior sample is blue
  (`repaint_smaller_false_false`, `repaint_uniform_offset_no_render_false_false`).
  With it, the sample inside the second fill is blue and every outside
  sample shows the green parent (`repaint_uniform_origin_render_false_false`,
  `repaint_uniform_offset_false_false`). Each of the four records two calls
  with the whole bounds, and the sample renders add no further calls.
  Thus for these uniform-first-drawing inputs, the intervening render
  determines the outside-fill result independently of fill location.
  The four `repaint_pattern_no_render_<clears>_<opaque>` probes omit only the
  intermediate sample render from the corresponding four-patch cases.
  All four again record two whole-bounds calls, with no additional call on
  final render. The blue second fill is visible in every case. Outside it,
  the nonopaque view shows the green parent with either clearing setting
  (`repaint_pattern_no_render_false_false`,
  `repaint_pattern_no_render_true_false`); the opaque view retains all four
  original patch colors with either clearing setting
  (`repaint_pattern_no_render_false_true`,
  `repaint_pattern_no_render_true_true`). Comparing with the corresponding
  intervening-render goldens above, the nonopaque patterned view has the
  same sampled result with or without that render, while the opaque
  patterned view retains the first drawing only without the intervening
  render.
- Q38. With clearing false the empty partial redraw retains the first magenta
  fill everywhere sampled; with clearing true all sampled points show parent
  green, and render adds a third call after the two display calls
  (`partial_empty_false`, `partial_empty_true`). These answers cover a
  uniform first drawing. For a four-patch first drawing with intervening
  sample render, the empty partial redraw retains all eight interior samples
  inside and outside the invalid rectangle when clearing is false (either
  opacity) or clearing and opacity are both true. With clearing true and
  opacity false all eight samples show green parent and the sample render
  produces a third call. The exterior parent sample is green in every case
  (`partial_empty_pattern_*`, suffixes are clears then opaque).
- Q39. Changing the background marks and draws a second time; the blue square
  is surrounded by the replacement yellow background (`background_replacement`,
  `mutation_background`).

### Sampled content

- Q40. At scales 1, 2, 3, with zero or offset origin, the four patch samples
  are red, blue, yellow and purple in the same order; each draws once
  (`pattern_*_zero`, `pattern_*_offset`).
- Q41. For every mode except redraw the placement matrix records one original
  draw and no additional draw on resize or render. The interior samples for
  the enlarged 90×80 bounds show stretched scaleToFill, centered aspect fit
  and fill, and unscaled content at the nine named placements as in the
  working model. Across the matrix (including Q42), all 3,860 recorded
  sample colors agree with that model at the probe's pixel centers.
  Corresponding scale-1 and scale-2 sample arrays are identical. Content
  extending outside the new bounds is visible with clipping false and
  replaced by the green parent at exterior sample points with clipping true.
  This applies to oversized aspect-fill and named-position content.
  The individual sample arrays are the oracle for each configuration
  (`placement_<mode>_<width>_<height>_<scale>_<clips>`).
- Q42. Under redraw the matrix records a second call with the new bounds;
  the fixed-size painted patches are drawn at the original point coordinates
  and clipped by the new backing bounds (`placement_redraw_*`).
- Q43. The overlap sample shows the subview above the drawing and background;
  samples with parent-view alpha 0.5 are the composited group over green
  (`drawing_layer_order`).
- Q44. Without clipsToBounds the corner sample is painted magenta; with it
  the corner shows green parent while both interior samples stay magenta
  (`rounded_drawing_false`, `rounded_drawing_true`).
- Q45. The sample outside either side of the bounds is green with clipsToBounds
  false; inside it is blue (`outside_drawing`).
- Q46. Scale change 1 to 2 produces a second call with scale-2 transform and
  preserves the four patch samples (`scale_replacement_samples`).

## How the probes record

1. Subclass `UIView` in the probe with stored properties that have initial values, so that both initializers are
   inherited: a list for the log, a limit of calls and a closure for the drawing. Such a class is private to the
   probe, so record values with `r.record`; a structural snapshot adds nothing here.
2. Record each call as an entry of one array in order, never through a key made per call. Copy rectangles and
   the transform into plain numbers (PROMPT.md §7.3, 1e-6), not `.geometry`: a tolerance of one pixel would hide
   Q28. Null and infinite rectangles are recorded with the default kind.
3. Never keep the context after the call. Record facts about it, and identity only as a comparison made inside the call.
4. The cycle for views in no window is `layer.displayIfNeeded()` on each view, confirmed by Q8 and Q9.
   Each probe records the call log after its cycle, including cycles that did nothing.
   A sampling control records the resulting drawing.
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

The following inputs remain outside the recorded answers.

- A shown window's cycle over hidden or zero-alpha views. The target leaves them marked until they
  show. Input: the log of a hidden drawing view in a shown window after `CATransaction.flush()`.
- The order between two shown windows. The target draws back to front. Input: one marked view in each.
- An unnamed mode assigned while the mode is not `scaleToFill`. The target keeps the mode.
- The scale a view without `draw(_:)` takes in a window. The target traps on reading it unless it was
  assigned. Input: `contentScaleFactor` of a plain view in a shown window.
- A `UILabel` subclass overriding `draw(_:)`. The target traps when it would draw.
- The default drawing and the layer display of the framework's other views (`UILabel`, the controls,
  `UIScrollView`, the bars, `UIWindow`) and of their subclasses. The target traps in
  `draw(_:)`, also when an override calls `super`, and in `display()` of a view that does not
  override it. Input: `draw(_:)` and `layer.display()` with the contents read after, on each.
- `isOpaque`, `contentMode`, `clearsContextBeforeDrawing` and `contentScaleFactor` of those views and
  their subclasses, also of one that overrides `draw(_:)`. The target traps on them; marking such a
  subclass with `setNeedsDisplay` works. Input: the four values of each before and after a display.
- A background color beside content that does not cover the bounds. The target fills the bounds with
  the color there. Input: samples after a resize under `center` with a translucent background.
- What counts as a redraw that draws nothing (Q38). The target counts drawing calls, so a redraw
  that only clears is not one; with a background color it always makes a new image. Input: a
  `clear(_:)` alone and an empty redraw with a background, each with the sample render of Q38.
- An opaque view with a background color drawn twice without rendering. The target fills the new
  content with the color.
- A contents scale that is not finite assigned after the view has drawn. The target does not draw
  and rendering the old contents traps.

- Other screens than the pinned device's. Input that would settle it: Q1 and Q22 in a shown window on a device of
  another scale.
- Very large bounds, for which a layer may not use one bitmap. Input: the log for a view of 5,000 by 5,000 points,
  within a memory limit.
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
The public oracle goldens are present. The Linux baseline is listed in
[known gaps](../../known-gaps/UIKit/DrawRect.md).
