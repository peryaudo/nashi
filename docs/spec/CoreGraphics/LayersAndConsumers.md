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

## Unspecified: confirm with a probe

Writes are observed through an image destination on the consumer, pixels through a bitmap context.

Layers:

- U1. `init` for a size of zero width or height, a negative size, and a fractional size such as
  10.5 × 3.25: nil or a layer, and what `size` then gives.
- U2. `size` against the requested size when the source context has a CTM scaled by 2, or was
  translated: unchanged, or scaled.
- U3. The layer context's `width`, `height`, `bytesPerRow`, `bitsPerComponent`, `bitmapInfo`,
  `colorSpace` and `data` for a source that is RGBA 8-bit, gray, alpha-only, or a larger bitmap;
  with a fractional size, whether the pixel dimensions round up, down or to nearest.
- U4. The layer context's `ctm` for a source with identity, scaled, translated and rotated CTMs:
  whether the source's scale raises the layer's pixel count, and whether translation or rotation
  carry over.
- U5. Whether fill color, alpha, blend mode, line width, antialiasing, interpolation quality, shadow
  and clip set on the source before `init` show in the new layer context, or it starts with defaults.
- U6. Contents of a new layer: all transparent, and for a gray source without alpha, black, white or
  transparent when drawn over a colored destination.
- U7. Whether `context` answers the same object on each read, and whether it is nil in any case.
- U8. `draw(_:at:)` and `draw(_:in:)`: which layer corner lands on the point in unflipped and flipped
  destinations; a fractional point (snapped or resampled); resampling at scale factors 2, 0.5 and
  1.5, with `interpolationQuality` none and default, in the pixels next to a hard edge, beside the
  same content drawn as the image of the layer context.
- U9. A rectangle with negative width or height (mirrored or standardized) and with zero width.
- U10. Whether the destination's alpha, blend mode, shadow, clip, rotation and fill color apply to a
  drawn layer, and whether the layer composites as one (a shadow of the whole, not of each shape).
- U11. Tiling by repeated `draw(_:at:)` at offsets of the layer's size: seams at integral and
  fractional offsets. Drawing the layer again after its context changed: old or new contents.
  Drawing a layer into its own context.
- U12. A layer drawn into a context other than its source, with another color space or CTM scale.

Consumers:

- U13. `init(data:)` on data that already holds bytes: after a finalized destination, appended after
  them or replacing them; two consumers or two destinations on one data.
- U14. When bytes arrive: whether data length or `putBytes` calls grow at `AddImage`, or only at
  `Finalize`; whether the bytes equal those of `CGImageDestinationCreateWithData` for the same image.
- U15. `init(url:)`: a non-file URL, a path in a missing directory, an existing file (nil, truncated
  at creation, or replaced at finalize), and whether a file exists when nothing was written.
- U16. `init(info:cbks:)` with `putBytes` nil: nil or a consumer. With `info` nil.
- U17. `putBytes` that returns 0, fewer bytes than asked, or more: whether it is called again, with
  which remaining count, and what `Finalize` answers. The sizes of the calls for a large image.
- U18. Whether the callbacks structure is copied at `init` (changing the caller's copy afterwards).
- U19. When `releaseConsumer` runs: at the consumer's release, or only once the destination holding
  it is released too; how many times; whether it runs when `init` returns nil.

Values and identity:

- U20. `CGLayer.typeID` and `CGDataConsumer.typeID` equal `CFGetTypeID` of an instance, differ from
  each other; equality of two instances made alike.
- U21. The `rawValue` of every case of `CGToneMapping` and `CGComponent`, and which of the raw values
  0 to 7 give nil. These domains are to be recorded whole.
- U22. `CGDataConsumerCallbacks()`: both members nil.
- U23. `DefaultOptions()`, `EXRGammaOptions()` and `ITURecommendedOptions()`: the value of every
  property, against the documented defaults of the other initializer.
- U24. The `ID` type of `CGContentToneMappingInfo`'s `Identifiable` conformance
  (`String(reflecting:)` of it) and the `id` of each case, with equal and unequal payloads. No page
  gives it, so the target declares no such conformance yet.

## Oracle answers

None yet.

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

