<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/LayersAndConsumers

`CGLayer`, `CGDataConsumer` with its callbacks, and the types of `CGContext`'s tone mapping members.

## Sources

Fetched 2026-12-22 from developer.apple.com (the JSON form of each reference page under
`https://developer.apple.com/tutorials/data/documentation/...`), at most one page per second. `D`
stands for `https://developer.apple.com/documentation/coregraphics`. The `url` of each entry of
`api-docs/CoreGraphics.json` is the page of that symbol.

| Tag | Page |
|---|---|
| [layer] | D/cglayer and the pages of its members |
| [at] | D/cgcontext/draw(_:at:) |
| [in] | D/cgcontext/draw(_:in:) |
| [guide] | https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d/dq_layers/dq_layers.html (Quartz 2D Programming Guide, "Core Graphics Layer Drawing"; archived) |
| [cons] | D/cgdataconsumer and the pages of its members |
| [cbs] | D/cgdataconsumercallbacks, D/cgdataconsumerputbytescallback, D/cgdataconsumerreleaseinfocallback |
| [dest] | https://developer.apple.com/documentation/imageio/cgimagedestinationcreatewithdataconsumer(_:_:_:_:) |
| [tone] | D/cgtonemapping, D/cgcomponent and the pages of their cases and initializers; D/cgcontenttonemappinginfo-swift.enum and the pages below it |

## Scope

- `CGLayer` and `CGDataConsumer`, whole (`"membersTranscribed": true`), with
  `CGDataConsumerCallbacks` and the two callback types.
- `CGToneMapping`, `CGComponent` and `CGContentToneMappingInfo` with its two nested enumerations
  and three option structures.
- `CGImageDestinationCreateWithDataConsumer(_:_:_:_:)`, the way a consumer is written to without
  PDF output. Its entry is filed under `ImageIO/ImageDestination`, the owner of the type it makes.
- The members of `CGContext` that draw a layer or name these types have their entries in
  `CoreGraphics/CGContext`.

On the target `init(data:)` of the consumer and `CFMutableData` are declared in `Foundation`,
because `CoreGraphics` lies below `NSMutableData`; their second entries, in
`api-docs/Foundation.json`, are filed under `Foundation/ValueClasses`.

PDF output (`CGContext(consumer:mediaBox:_:)`) and tone mapping itself are not part of this area;
they trap with their names. The text types belong to the areas of `CoreText`.

## Documented behavior

### Layers

- A layer is an offscreen context for drawing that is reused [layer] [guide].
- It is made from a graphics context, a size in default user space units relative to that context,
  and a dictionary that is reserved and is to be nil. The result is optional [layer].
- The layer takes on the characteristics of that context: resolution, color space, pixel format and,
  by [guide], graphics state settings. The guide says the size may be left to that of the context;
  the Swift declaration has no default [guide] [layer].
- `context` is the layer's own context, not the one it was made from. It is of the same kind as the
  latter and takes any drawing. `size` is the layer's width and height [layer] [guide].
- `draw(_:in:)` draws the layer's contents into a rectangle of the current user space, scaling them
  to fit it [in].
- `draw(_:at:)` is the same as drawing into the rectangle whose origin is the point and whose size
  is the layer's [at].
- The destination need not be the context the layer was made from. When drawn, the layer's colors
  are matched to the destination [guide].

### Data consumers

- A consumer is a destination for bytes [cons]. It is made from mutable data, from a URL, or from
  callbacks with an `info` pointer; each initializer is optional [cons].
- `putBytes` receives `info`, a buffer and a count, copies that many bytes and returns the number
  copied; it returns 0 when no more can be written [cbs].
- `releaseConsumer`, which may be nil, receives `info` when the consumer is freed [cbs].
- `CGImageDestinationCreateWithDataConsumer` makes an image destination that writes to the consumer,
  with a type identifier, the number of images and reserved options that are to be nil. It returns
  nil on an error [dest]. The rest of the destination is `ImageIO/ImageDestination`.

### Tone mapping types

- `CGToneMapping` and `CGComponent` are enumerations with `UInt32` raw values. No page states a raw
  value. `CGToneMapping.headroomAdaptiveGainCurve` is new in iOS 27.0, later than the pinned
  simulator: it has an entry, no compile probe and no case on the target [tone].
- `CGContentToneMappingInfo` has the cases `none`; `default`, `imageSpecificLumaScaling` and
  `referenceWhiteBased`, each with a `DefaultOptions`; `ituRecommended` with an
  `ITURecommendedOptions`; `exrGamma` with an `EXRGammaOptions`. It and its nested types are
  `Equatable` and `Hashable`; the enumeration itself is also `Identifiable` [tone].
- Documented default arguments [tone]:
  `DefaultOptions(contentAverageLightLevel:preferredDynamicRange:)` takes `.relative(0.0)` and
  `.standard`; `EXRGammaOptions(defog:exposure:kneeHigh:kneeLow:)` takes 0, 0, 5 and 0;
  `ITURecommendedOptions`'s four flags are each `true`. Each structure also has `init()`.
- `LightLevel` is `relative(Float)` or `nits(Int)`; `DynamicRange` is `standard`, `constrained` or
  `high` [tone].

## Compile probes

The area has a bound of sixty public probes, so entries share one compile probe per type:
`compile_CGLayer`, `compile_CGDataConsumer`, `compile_CGDataConsumerCallbacks` (with the two callback
types), `compile_CGDataConsumer_init_data` (imports `Foundation`),
`compile_CGImageDestination_consumer`, `compile_CGToneMapping`, `compile_CGComponent`,
`compile_CGContentToneMappingInfo` (type, cases, `Equatable`, `Hashable`),
`compile_CGContentToneMappingInfo_Identifiable`, and one per nested type,
`compile_CGContentToneMappingInfo_<Type>`. A probe names every member of its group with full types
and calls nothing. The tone mapping ones need an availability condition (iOS 18.0 and 26.0).

## Oracle answers

Probe names are under `CoreGraphics/LayersAndConsumers`. The questions were numbered U1 to U24.

Layers:

- U1. A side of zero or a negative one gives nil; a fraction rounds up, and `size` gives the rounded
  sides (`size_degenerate`, `context_pixel_rounding`: 0.25 × 0.75 gives 1 × 1).
- U2. `size` is what was asked whatever the source's CTM (`size_source_ctm`).
- U3, U4. The layer context reports no bitmap: every dimension and the bitmap and alpha information
  are zero, the color space and `data` are nil, and `makeImage()` is nil, for RGB, gray and
  alpha-only sources (`context_format_rgba`, `context_format_gray_alpha`, `context_pixel_rounding`,
  `scale_double`). Its CTM is the identity whatever the source's (`ctm_scaled_source`,
  `ctm_rotated_translated_source`). So it is for the contexts of `UIGraphicsImageRenderer`,
  `UIGraphicsBeginImageContextWithOptions` and a view's `draw(_:)` (`ctm_scaled_source`,
  `ctm_rotated_translated_source`). A renderer's, an image context's and a standalone `CALayer`'s layer has one
  pixel for each point whatever the scale, and is resampled when drawn (`ctm_scaled_source`,
  `size_source_ctm`). A layer made in a view's `draw(_:)` or in the `draw(in:)` of a view's own
  layer has the view's scale, 1.5 included, which its CTM and clip leave out
  (`ctm_rotated_translated_source`, `size_source_ctm`). There a pixel that `fill(_:)` covers in part
  takes the coverage twice: at the edge of a quarter, a half and three quarters 16, 63 and 143 of
  255 and at a corner 16, on both axes, whether the layer is drawn into the view or into a bitmap
  context; a translucent fill likewise. The edges of an ellipse and of a stroke are those of a direct
  draw (`ctm_rotated_translated_source`).
- U5. It starts with default fill color, alpha, blend mode, line width, shadow and clip
  (`state_fill_inheritance`, `state_clip_shadow_stroke`).
- U6. A new layer is transparent, for an RGB and for a gray source (`new_layer_contents`).
- U7. `context` is not nil, is one object and is not the source (`context_identity`).
- U8. The layer's lower left corner lands on the point in an unflipped destination, and the picture
  is flipped with a flipped one (`draw_at_unflipped`, `draw_at_flipped`). Drawing gives the pixels
  of drawing the same content as an image (`draw_at_fractional`, `scale_double`,
  `scale_one_and_half`), except at a reduction with the default quality, where the layer's edge
  stays hard while the image is filtered (`scale_half`).
- U9. A negative side is standardized, not mirrored; a zero width draws nothing
  (`draw_in_degenerate_rect`).
- U10. The destination's alpha, blend mode, clip, rotation and shadow apply to the layer as one
  picture (`destination_alpha_blend`, `destination_clip_rotation`, `destination_shadow`). A layer of an
  alpha-only context paints its coverage in the destination's fill color
  (`context_format_gray_alpha`).
- U11. Offsets tile as images do; a layer drawn again shows its new content; drawing a layer into its
  own context copies the content it had (`tiling_offsets`, `redraw_after_change`,
  `draw_into_own_context`).
- U12. A layer is drawn into a gray destination and one with a scaled CTM (`other_destination`).

Consumers:

- U13. The data's bytes stay until the first write, which replaces them; later writes of the same
  consumer follow, and another consumer replaces again (`data_existing_bytes`, `data_shared`).
- U14. Bytes arrive at `Finalize`, and are those of `CGImageDestinationCreateWithData`
  (`data_arrival`, `callbacks_arrival`).
- U15. A file URL makes or empties the file at `init`; a missing directory gives nil; a web URL gives
  a consumer, and finalizing into it answers true (`url_file_lifecycle`, `url_unwritable`).
- U16. A consumer is made without `putBytes` and with a nil `info` (`callbacks_without_writer_held`,
  `callbacks_nil_info`). Without `putBytes`, `Finalize` answers false
  (`callbacks_without_writer_finalized`).
- U17. The bytes are offered in one call. After a partial write the rest is offered; after 0 nothing
  more is, and `Finalize` answers false (`callbacks_large_image`, `callbacks_partial_writes`).
  After a `putBytes` that takes 7 more than offered, one more call offers -7, the remainder as the
  `size_t` it wraps to, and `Finalize` answers false (`callbacks_overreported_writes`).
- U18. The structure is copied (`callbacks_copied_at_creation`).
- U19. `releaseConsumer` runs once, when the last holder of the consumer goes, a destination among
  them (`release_timing`).

Values and identity:

- U20. Each type ID is that of its instances, and instances are equal to themselves alone
  (`type_identity`).
- U21. `CGToneMapping` is 0 to 5 in the order declared; `CGComponent` is `unknown` 0, `integer8Bit` 1,
  `integer16Bit` 2, `integer32Bit` 3, `float32Bit` 4, `float16Bit` 5, `integer10Bit` 6. A raw value
  without a case still makes a value (`tone_mapping_raw_values`, `component_raw_values`).
- U22. `CGDataConsumerCallbacks()` has both members nil (`callbacks_empty_init`).
- U23. The empty initializers give the documented defaults (`option_defaults`).
- U24. `ID` is `CGToneMapping`; cases that differ only in options share an `id`, and each case has its
  own: the tone mapping of the same name, `none` for `none` (`tone_info_identifiers`).

## Not probed

- Layer size: a NaN or infinite side, or one beyond `Int`, gives nil on the target.
- `auxiliaryInfo` other than nil is ignored.
- A layer made from a context of more than 8 bits per component traps.
- A layer made from the context of a view's `CGLayer`, in a view at a scale below one, or with a side that the view's
  scale does not take to whole pixels traps: its pixels and CTM in each would settle it.
- In a view's layer, a rectangle filled through a path, several or rotated rectangles, and the edges
  of an image or a gradient: the target takes the coverage twice for `fill(_:)` alone. A shadow
  traps.
- A file URL that names a FIFO or a socket gives nil on the target.
- What a finalize that fails leaves in a consumer: the target writes nothing.

## Asked after the fourth answers

Probe names are under `CoreGraphics/LayersAndConsumers`; no answer is recorded here yet.

- A view's layer at scale 1: a corner, an ellipse, a stroke along half pixels and a translucent
  fill, through the layer and directly (`ctm_rotated_translated_source`). The ellipse's values are
  the curve rasterizer's: the probe now records only whether the layer's equal a direct fill's, and
  the values of the direct fill are `CoreGraphics/EdgeCoverage/small_filled_ellipse_block`.
- Layers of the contexts of a `CALayer`'s `draw(in:)`, of a view's backing layer (a `layerClass`
  that overrides `draw(in:)`) at scales 1 and 2, and of a view's `draw(_:)` at scale 1.5
  (`size_source_ctm`).

## Asked after the sixth answers

Probe names are under `CoreGraphics/LayersAndConsumers`; no answer is recorded here yet.

- A view's layer at scales 1 and 2: `fill(_:)` of several rectangles, apart and meeting inside a
  pixel, a rectangle under a rotated, a quarter-turned and a sheared CTM, and a rectangle filled as a
  path, each beside a direct fill; and `userSpaceToDeviceSpaceTransform` beside `ctm`, fresh and
  after a translation and a scale (`ctm_rotated_translated_source`).
- `userSpaceToDeviceSpaceTransform` of the layers of the other sources (`size_source_ctm`).

## Ended the process

- A `CGDataConsumer` made by `init(info:cbks:)` with `putBytes` nil, a `releaseConsumer` and a
  non-nil `info`, held only inside an autorelease pool that then drains, with nothing written to it:
  the oracle host's process ended, with no message, in each of two runs. The report does not say
  whether the initializer or the consumer's release was the ending call. No general precondition can
  be given.
- One step short: the same initializer with the consumer never released
  (`callbacks_without_writer_held`, with and without `releaseConsumer`).
- Nearest inputs: `putBytes` present with `releaseConsumer` nil and `info` nil, released after
  writing (`callbacks_nil_info`); both callbacks present, released unused (`release_timing`).

