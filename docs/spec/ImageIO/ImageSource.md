<!-- SPDX-License-Identifier: Apache-2.0 -->
# ImageIO/ImageSource

Spec memo for `CGImageSource` reading PNG, JPEG, GIF and WebP data (PROMPT.md §7.6 step 2, a
baseline area: nothing under `Sources/`). Documentation summaries are in our own words. The public oracle goldens are committed. Observations below cite their probe names.

## Sources

Fetched 2026-12-18 from developer.apple.com (the JSON form of each reference page), at most one page
per second. `IO` is https://developer.apple.com/documentation/imageio, `CF` is
https://developer.apple.com/documentation/corefoundation, `UT` is
https://developer.apple.com/documentation/uniformtypeidentifiers/uttype-swift.struct.

| Tag | Page |
|---|---|
| [S] | IO/cgimagesource |
| [data] | IO/cgimagesourcecreatewithdata(_:_:) |
| [inc] | IO/cgimagesourcecreateincremental(_:), IO/cgimagesourceupdatedata(_:_:_:) |
| [image] | IO/cgimagesourcecreateimageatindex(_:_:_:) |
| [thumb] | IO/cgimagesourcecreatethumbnailatindex(_:_:_:) |
| [primary] | IO/cgimagesourcegetprimaryimageindex(_:) |
| [id] | IO/cgimagesourcegettypeid() |
| [type] | IO/cgimagesourcegettype(_:), IO/cgimagesourcecopytypeidentifiers() |
| [count] | IO/cgimagesourcegetcount(_:) |
| [props] | IO/cgimagesourcecopyproperties(_:_:), IO/cgimagesourcecopypropertiesatindex(_:_:_:) |
| [status] | IO/cgimagesourcegetstatus(_:), IO/cgimagesourcegetstatusatindex(_:_:) |
| [enum] | IO/cgimagesourcestatus, with its six case pages and `init(rawValue:)` |
| [hint] | IO/kcgimagesourcetypeidentifierhint |
| [cache] | IO/kcgimagesourceshouldcache, IO/kcgimagesourceshouldcacheimmediately |
| [float] | IO/kcgimagesourceshouldallowfloat |
| [make] | IO/kcgimagesourcecreatethumbnailfromimageifabsent, IO/kcgimagesourcecreatethumbnailfromimagealways |
| [max] | IO/kcgimagesourcethumbnailmaxpixelsize |
| [turn] | IO/kcgimagesourcecreatethumbnailwithtransform |
| [sub] | IO/kcgimagesourcesubsamplefactor |
| [P] | IO/image-properties and IO/individual-image-properties, with the pages of the keys in Scope |
| [gif] | IO/gif-image-properties, with the pages of its keys |
| [jfif] | IO/jfif-image-properties, with the pages of its keys |
| [png] | IO/png-image-properties, with the pages of the keys in Scope |
| [webp] | IO/webp-data, with the pages of its keys |
| [late] | IO/kcgimagepropertyimageindex, IO/kcgimagepropertypngpixelsaspectratio, IO/kcgimagepropertypngtransparency |
| [tiff] | IO/tiff-image-properties, with the pages of the five keys in Scope |
| [exif] | IO/exif-dictionary-keys, with the pages of the four keys in Scope |
| [orient] | IO/cgimagepropertyorientation, with its eight case pages and `init(rawValue:)` |
| [guide] | https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/ImageIOGuide/imageio_source/ikpg_source.html (archived Image I/O Programming Guide) |
| [CFx] | CF/cfarray, CF/cftypeid, CF/cfdictionary, CF/cfboolean, CF/cfnumber |
| [UT] | UT/png, UT/jpeg, UT/gif, UT/webp |

## Scope

The 149 entries of `api-docs/ImageIO.json` with `"area": "ImageIO/ImageSource"`:

- `CGImageSource` and 14 functions: creation from data, the incremental source and its update, image
  and thumbnail at an index, primary index, type ID, type, supported types, count, container and
  image properties, the two statuses.
- `CGImageSourceStatus` and `CGImagePropertyOrientation`, whole.
- Nine option keys: the hint, the two cache keys, float, the four thumbnail keys, subsampling.
- 83 property keys and color model values: the common ones ([P]), and those of the GIF, JFIF, WebP
  and PNG dictionaries ([gif], [jfif], [webp], [png], [late]); of TIFF the dictionary, orientation,
  the two resolutions and the unit; of Exif the dictionary, color space and the two dimensions.
- `CFArray` and `CFTypeID`, as names the signatures need. `CFDictionary` and `CFString` have entries
  from `CoreGraphics/CGColor`, `CFData` gets them from `CoreGraphics/CGImage`.

How the entries were transcribed: signatures and availability are what each page states, and a
platform without a version is left out; `==`, `hash(into:)`, `hashValue` and `rawValue` carry
`requirementOf` and the protocol's page. Every entry but the conformances has a compile probe of its
own. `SendableMetatype` has no entry.

Not in this area: `CGImage` as a value and its layouts (`CoreGraphics/CGImage`), drawing it
(`CoreGraphics/ImageDrawing`), writing files and the PNG filter constants
(`ImageIO/ImageDestination`), and what `docs/known-gaps/ImageIO/ImageSource.md` lists.

## Documented behavior

Creation [data] [hint] [S]
- The source reads a `CFData`; the options dictionary may be nil. The result is optional; no page
  says for which data or options it is nil.
- The hint is a type identifier given as a best guess, in the options at creation.

Type, count, primary index [type] [count] [primary] [id] [UT]
- The type is the uniform type identifier of the container, which may differ from that of the images
  inside. It is optional. The identifiers of the four formats are `public.png`, `public.jpeg`,
  `com.compuserve.gif` and `org.webmproject.webp`.
- The supported types are given as an array of identifiers.
- The count leaves thumbnails out.
- The primary index is 0 for every format but HEIF.
- The type ID is the Core Foundation type number of the class. It may change between releases and is
  not to be stored [CFx].

Status [status] [enum] [guide]
- Both functions work on any source and are of most use on an incremental one. The cases mean:
  complete, not complete, header being read, unknown type, invalid data, unexpected end.
- The page of the status at an index says an invalid index gives NULL, which the type cannot express
  (U9).

Properties [props] [P]
- The container's dictionary holds what applies to the whole, such as the file size [guide], and not
  necessarily to any one image. An image's dictionary holds its own. Both are optional; an invalid
  index gives nil.
- Values have Core Foundation types: numbers, booleans, strings, arrays, dictionaries. The format
  dictionaries are nested under their keys.
- Common keys: pixel width and height, DPI in both directions, bits per color sample, color model
  (one of four constants), profile name if known, alpha, indexed samples, float samples, orientation
  (a number with the TIFF and Exif meaning). The pages do not say which keys are present when the
  data does not state the fact.
- The keys of iOS 11 (file contents dictionary, image count, images, width, height, bytes per row,
  named color space, pixel format, primary image, thumbnail images) describe the file and each image
  in it. No page says which call returns them.

Timing of sequences [gif] [png] [webp]
- Delays are seconds in floating point. There is a clamped key and an unclamped one; the clamped one
  raises a smaller value to 100 ms for GIF and WebP and to 50 ms for APNG.
- The loop count of APNG is a number of plays with 0 for endless. For GIF it is worded as repeats,
  for WebP as plays; neither page explains 0.
- The frame info array holds one dictionary of timing per image. The canvas keys are the size of the
  main image.

Images [image] [cache] [float] [sub]
- The index starts at 0. An invalid index or an error gives nil.
- Caching of the decoded image is on by default on 64-bit systems. Immediate caching is off by
  default, and then decoding waits until the image is drawn.
- Float samples are off by default, and matter only to formats that can hold them.
- The subsample factor is the number 2, 4 or 8, for JPEG, HEIF, TIFF and PNG only. When the image
  does not support the factor, a larger or the full image comes back.

Thumbnails [thumb] [make] [max] [turn] [guide]
- "If absent" makes a thumbnail from the full image only if the data has none; "always" makes one
  regardless. Both are off by default. Without a maximum size the result has the full size.
- The maximum pixel size limits both width and height.
- The transform option turns and scales the thumbnail to the orientation and pixel aspect ratio of
  the full image. It is off by default.

Incremental sources [inc] [guide]
- The source starts empty. Each update passes all the data so far, not only the new part, and says
  whether the data is complete. An image may be asked for before the end, to draw the part received.
  The status at the index tells when the image is complete.

Orientation [orient]
- A case names how the stored pixels lie relative to the intended display. The page gives the raw
  value 5 for `leftMirrored`, says the values are those of TIFF and Exif, and that they differ from
  those of `UIImage.Orientation`.
- With `w` by `h` stored pixels `E(column, row)`, counted from the first stored row, the displayed
  pixel `D(x, y)` from the top left is as below. The table is derived here from where each page puts
  the origin and the axes.

| Case | D(x, y) | Displayed size |
|---|---|---|
| `up` | E(x, y) | w × h |
| `upMirrored` | E(w-1-x, y) | w × h |
| `down` | E(w-1-x, h-1-y) | w × h |
| `downMirrored` | E(x, h-1-y) | w × h |
| `leftMirrored` | E(y, x) | h × w |
| `right` | E(y, h-1-x) | h × w |
| `rightMirrored` | E(w-1-y, h-1-x) | h × w |
| `left` | E(w-1-y, x) | h × w |

## How the probes get inputs and record

- Every input is a byte array in the probe, encoded by the probe author with free tools on Linux. No
  file of Apple's, and no bytes ImageIO encoded. State in a comment the tool, the size and the colors.
- Images are small, but larger than 8 by 8 for JPEG and lossy WebP, with flat areas of at least 16 by
  16 so that a sample stays 4 pixels or more from any color edge. Use four quadrants of different
  colors with unequal red, green and blue and unequal width and height, so that a flip, a turn or a
  channel swap shows.
- A property dictionary is recorded whole, recursively, under the key strings the dictionary itself
  holds, with booleans kept as booleans. A probe that looks up only expected keys would miss the
  others.
- Pixels are recorded two ways, with separate keys. (a) The image is drawn at its own size into an
  RGBA, 8-bit, `premultipliedLast` context in sRGB, and samples are recorded with `.sample`. (b) The
  image's own layout: width, height, bits per component and pixel, bytes per row, alpha info, bitmap
  info, color space name and model, and the bytes of one pixel per quadrant from its data provider.
- Samples of JPEG and lossy WebP carry the rounding of the decoder. Choose colors and quality so that
  the candidate answers differ by far more than 2/255.
- The text of a type ID is never recorded, only whether it is equal or different.
- An option whose effect is memory or time only is probed by its results being unchanged.

## Oracle observations

Probe names below refer to the public goldens in
`conformance/goldens/ImageIO/ImageSource/`. A family of names refers to the
individual JSON records for each input. These records retain the complete
dictionaries, layouts and sample values.

### Names and values

- U1. `compile_uikit_import_visibility` and `compile_type_CGImageSource` both
  built. The former records compiled=true with UIKit as the only framework
  import, resolving ADR-0255 in favor of visibility through UIKit.
- U2. `CGImageSourceStatus_values` gives unexpected EOF, invalid data, unknown
  type, reading header, incomplete, complete as -5, -4, -3, -2, -1, 0.
  `CGImagePropertyOrientation_values` gives 1 through 8 in the orientation
  table's order. The respective `_raw_boundaries` probes preserve -100 and 100
  for status and 0 and 9 for orientation.
- U3. The complete constant strings are recorded by `constant_strings_0`
  through `constant_strings_7`; use those entries individually.
- U4. `class_reflection` gives `__C.CGImageSourceRef` and `__C.CFArrayRef`.
  The enum `_reflection` probes give `__C.CGImageSourceStatus` and
  `__C.CGImagePropertyOrientation`, with values reflected as
  `__C.CGImageSourceStatus(rawValue: -5)` and
  `__C.CGImagePropertyOrientation(rawValue: 1)`.
- U5. `supported_identifiers` records the full ordered and sorted lists.
  All four scope identifiers are present, the list is unique and repeat calls agree.
- U6. `source_identity` gives self equality and equal self hashes, unequal
  separate sources made from the same data, matching source type IDs and a
  different data type ID.

### Creation, type, status

- U7. `invalid_empty` creates a source with nil type, zero count, status -4,
  index status -5, nil container and no image. The other `invalid_*`,
  `{png,jpeg,gif,webp}_{signature,header,middle,short,extra}` goldens record
  each malformed input separately. Recognized truncated data can already
  have status 0, even with zero images (GIF and WebP middle cuts).
  `png_wrong_header_crc` and `png_zero_width` give count 1, both statuses 0,
  an empty frame dictionary and no image. `png_wrong_pixel_crc` still gives
  the ordinary frame dictionary and an image.
- U8. `source_png`, `source_jpeg`, `source_gif`, `source_webp` give the
  documented identifiers, count 1, primary index 0 and both statuses 0
  before and after successful image creation.
- U9. The `outside_*` probes record the invalid-index results independently
  for properties, image, thumbnail and status at -1, 1 and Int.max.
  For example `outside_png_status_minus1`, `outside_jpeg_status_1` and
  `outside_webp_status_9223372036854775807` return -4. This contradicts
  the status page's claim that the result is NULL.
- U10. The `hint_{png,jpeg,gif,webp}_0` through `_5` records show the
  type/count/status with correct, incorrect and unrecognized hints.
  `short_hint_png` has nil type and count 0 despite the hint.
  `source_options_numeric_hint` still creates a complete PNG.
- U11. `source_options_empty` and `source_options_unknown` record creation
  and the property dictionaries for those options.
- U12. `mutable_data_ownership` draws the changed data (90, 220, 40),
  so the source can observe mutation before decoding.

### Properties

- U13. `properties_png` and `properties_jpeg_conflicting_density` have
  FileSize alone in the container; sequence and GIF/WebP container records
  also have their format dictionary. The `*_extra` records give the
  trailing-byte cases. `incremental_empty` gives nil container.
- U14. The `properties_png` and its gray, gray_alpha, rgba, rgb16,
  mono, palette, palette_transparency and interlaced variants give whole
  dictionaries. RGB8 has Depth 8 and no HasAlpha or IsIndexed;
  palette_transparency has Depth 8, ColorModel RGB and HasAlpha true.
- U15. The `properties_png_{gama,chrm,srgb,text,itxt,phys,orientation}_*`
  and palette transparency records give the exact metadata dictionaries.
  `properties_png_phys_70` gives 2000/4000 pixels per meter and 51/102 DPI
  (rounded); `properties_png_phys_71` gives PixelAspectRatio 2 and no DPI.
  Ordinary RGB PNG has no DPI key.
- U16. `properties_jpeg` and the gray, progressive, cmyk, no_jfif and
  density variants give whole dictionaries. In
  `properties_jpeg_density_2`, JFIFVersion is [1,0,1], density 120/240
  becomes 304.799988/609.599976 DPI and ProfileName is sRGB IEC61966-2.1.
- U17. The `properties_jpeg_orientation_0` through `_9` records give
  orientation metadata; e.g. 9 becomes 1 both at top level and in TIFF
  while dimensions stay 48 × 32. `properties_jpeg_conflicting_density`
  uses TIFF DPI 144/96 rather than JFIF 72/72, preserving both nested
  dictionaries. `properties_jpeg_conflicting_dimensions` retains Exif
  99 × 77 but uses the real 48 × 32 at top level.
- U18. `properties_gif_offset_frame` gives canvas dimensions 48 × 32
  for all frames, Depth 8, RGB, HasAlpha true only on the later frames.
  The container has HasGlobalColorMap true and no ImageColorMap.
  `properties_gif_local_color_map` gives HasGlobalColorMap false,
  RGB Depth 8 and no frame GIF dictionary.
- U19. `properties_webp`, `properties_webp_lossy`,
  `properties_webp_translucent` and `properties_webp_offset_frame`
  give whole dictionaries. The offset frames all report canvas dimensions
  48 × 32 and have per-frame delay dictionaries.
- U20. `properties_gif_sequence_10` and `properties_gif_sequence_20`
  distinguish the short-delay replacement (0.01 becomes 0.1, 0.02 stays
  0.02); the WebP sequence probes likewise replace 0.01 by 0.1 and preserve 0.02.
  The exact WebP cutoff awaits observations for each integer millisecond
  from 11 through 19 (`properties_webp_sequence_11` through `_19`). APNG replaces
  0, 0.01, 0.02 and 0.049 by 0.05 (`properties_png_sequence_0`,
  `_10`, `_20`, `_49`), preserving the unclamped time. Thus the
  documented GIF/WebP minimum of 0.1 is a replacement for short delays,
  rather than a lower bound on all delays.
- U21. `sequence_loop_gif_{zero,one,three}` give 0, 2, 4;
  `gif_no_loop_extension` gives 1. The APNG and WebP loop series record
  the stored number. The loop count is in the container format dictionary.
- U22. The GIF and WebP offset-frame goldens show container CanvasPixelWidth,
  CanvasPixelHeight and FrameInfo, with DelayTime and UnclampedDelayTime
  in each frame-info entry. `properties_png_sequence_10` shows APNG
  FrameInfo with DelayTime alone; the individual image dictionary holds
  both times.

### Images

- U24. The `decode_*` goldens retain per-format layout and both pixel
  representations. `decode_png_gray` gives 8-bit gray, 8 bits per pixel
  and kCGColorSpaceGenericGrayGamma2_2; `decode_png_rgb16` gives 16-bit
  samples, 48 bits per pixel and kCGColorSpaceSRGB.
- U25. `decode_png_translucent` gives premultiplied provider samples
  (20,90,45,128) for the green quadrant; `decode_webp_translucent` gives
  straight samples (40,180,90,128). Both have zero provider bytes at the
  transparent sample and the same drawn samples.
- U26. `later_frame_{gif,png,webp}` and the `frame_composition_*` records
  capture canvas-size composites. The GIF and APNG background and previous
  disposal probes and WebP background probe sample the middle patch after
  disposal, the last patch and the outside. In the last-provider records,
  background disposal clears both middle-patch samples to transparent zero
  in GIF, APNG and WebP; previous disposal in GIF and APNG restores
  (40,180,90,255) and (230,170,35,255) from the first frame. APNG source blend preserves the
  translucent patch (20,110,50,128); over blend gives opaque colors
  (40,200,95,255) and (134,195,67,255) at the corresponding samples
  (`frame_composition_png_source`, `frame_composition_png_over`).
  WebP source and over have their own golden samples. These probes ask for
  the last frame first and then the middle frame.
- U27. `apng_default_excluded` returns count 2, with the first animation
  frame (105,40,190) at index zero.
- U28. The `option_kCGImageSourceShould*` and `float_{rgb16,sixteen}_*`
  goldens record layout and samples with both boolean values. For example
  `float_rgb16_true` retains 16-bit RGB and the 48-bit layout.
- U29. The `subsample_*` records give sizes and pixels for every listed
  factor. GIF and WebP at factor 2 retain 48 × 32. JPEG and PNG at factor
  3 yield 24 × 16; their odd-dimension factor-4 probes both yield 11 × 7.
- U30. `decode_jpeg_orientation_6` records the untransformed image
  dimensions and stored quadrant order.
- U31. `source_identity` records sameImage=true.
- U32. `png_middle` returns the full 48 × 32 with missing provider rows
  zeroed and drawn as opaque black. `jpeg_middle`, `gif_middle` and
  `webp_middle` have no image for their particular cuts.

### Thumbnails

- U33. The `thumbnail_{png,jpeg,gif,webp}_{none,disabled,absent,always}`
  records cover the four settings. In particular all four `_none`
  probes return a full-size 48 × 32 thumbnail, even without an embedded
  thumbnail or a make option.
- U34. The `thumbnail_jpeg_embedded_*` family uses a red 48 × 32 main
  JPEG and blue 20 × 12 Exif thumbnail. The nil-options golden returns
  the red main picture at 48 × 32. With max 10 it returns red at 10 × 7;
  with max 30 both if-absent and always return red at 30 × 20.
  With both make options false, the thumbnail is full size without a
  maximum but nil at maxima 10 and 30. These results demonstrate main-image
  decoding for this fixture. Whether ImageIO recognizes its embedded JPEG
  as a thumbnail needs independent confirmation before treating this as a
  general precedence rule.
- U35. `thumbnail_limit_*` gives 1 × 1 for limit 1, 7 × 5 for 7,
  12 × 8 for 12.5, and full 48 × 32 for 0, -1 and 64.
- U36. `thumbnail_orientation_1_false` through `_8_true` record all
  eight orientations with transforming enabled and disabled. For 6 the
  false case is 32 × 21 with stored quadrant order, true is 21 × 32
  with the lower-left quadrant first and upper-left second.
- U37. The thumbnail goldens include layout and drawn samples; e.g.
  `thumbnail_png_none` has 32 bits per pixel, alpha/bitmap info 6
  and provider bytes [255,210,35,70] versus the full image's
  [210,35,70,255]. `later_thumbnail_{gif,png,webp}` record later frames.

### Incremental sources

- U38. `incremental_empty` gives nil type, count 0, status -4,
  index status -5, nil container and no image.
- U39. The complete prefix observations are in
  `incremental_{png,jpeg,gif,webp,jpeg_progressive,gif_two_frame}_{fresh,growing}`,
  each with a `lengths` array of length, type, count, source status,
  index status, index-zero properties-present and image-present. For instance the
  fresh PNG changes from nil type at 9 bytes to public.png at 10, with
  count 1 and both statuses -1. Use the whole records to compare fresh and
  growing transitions.
- U40. All four `incremental_*_final` goldens change source status -1
  to 0 on finalizing the whole file.
- U41. All four `incremental_*_cut_final` records have both statuses 0
  for the tested cut, even with count zero in GIF and WebP. The
  `incremental_*_after_final` records test shorter updates after final;
  for example PNG remains complete with count 1. The separate
  `incremental_*_shorter` records test shorter updates before final.
- U42. The `incremental_*_suffix` probes record the result of passing only
  the new bytes. For WebP the type becomes nil, count 0, statuses -4/-3.
- U43. `partial_retained_png` and `partial_retained_jpeg` return full
  dimensions, with transparent zero samples in the missing region.
  The PNG's retained partial image gains the missing colors after update,
  while preserving its original layout. `partial_retained_interlaced`
  already returns the four sampled quadrant colors before the last update;
  its partial layout carries alpha info 3.
- U44. `update_nonincremental_*` records type, count and statuses after
  an update to an ordinary source. PNG remains complete with count 1,
  and the call returns.

## Unspecified: new probes awaiting oracle observations

- U15. `properties_png_{gray,rgb}_trns` and `decode_png_{gray,rgb}_trns`
  use nonpalette transparent color keys matching two quadrants. They record
  whole image properties, layout and both provider and drawn samples.
- U20. `properties_png_sequence_zero_denominator` sets both frame delay
  denominators to zero, with distinct nonzero numerators. The whole frame
  and container dictionaries retain the delay values.
- U23. The `properties_png_cache_*`, `properties_png_rgb16_float_*` and
  `properties_{png,jpeg}_odd_subsample_*` probes record complete container
  and frame dictionaries with nil options, options at source creation, and
  options at property copy time. The subsample inputs are 47 × 31.
- U26. `frame_order_*` uses identical bytes in independent sequential and
  last-first sources, capturing all three indexed layouts, provider and drawn
  samples at the same patch locations. The inputs cover GIF and APNG previous
  and background disposal, WebP background disposal, and both blend modes.
- U34. `properties_jpeg_exif_thumbnail` records the whole dictionaries and
  thumbnail metadata key explicitly. The new fixture has complete IFD0,
  Exif IFD and IFD1 directories, a red 320 × 240 primary and a blue 160 × 120
  compressed thumbnail. The installed Linux libexif independently extracted
  the exact thumbnail JPEG bytes. `thumbnail_jpeg_exif_without_primary_scan`
  omits the primary entropy scan and checks the primary and thumbnail on
  independent sources. Recognition by ImageIO still awaits an oracle result.
  The `thumbnail_jpeg_exif_*` selection probes cover all four make settings
  without a size limit and at maxima 80 and 240.
- U35. The string, NaN, positive and negative infinity `thumbnail_limit_*`
  inputs record image dimensions or nil without recording the nonfinite inputs.
  The aspect variants use 96 × 2 and 2 × 96 PNGs with limits 1, 8 and 24.
- U36. `thumbnail_png_phys_{70,71}_{true,false}` uses unequal pHYs densities
  with and without physical units. `thumbnail_orientation_*_omitted` omits
  the transform on JPEG orientations 2–8. Both record dimensions and samples.
- U41. `incremental_replace_format_{before,after}_final` replaces full PNG
  bytes by full JPEG bytes, then finalizes the replacement, recording type,
  count, statuses, properties and image presence at each step.
- U45. `incremental_options_*` records the same observations before feeding
  bytes, at a six-byte PNG prefix, at full data and at finalization. Options
  include nil, empty, correct/wrong/unknown/empty/numeric hints, and an unknown
  key.

## Not probed

- Memory use, decoding time, and when decoding happens: no public value shows it.
- Images of thousands of pixels, and whether a decoder limits the size.
- ICC profiles other than sRGB, and the color conversion they need. A profile file with a free license
  and samples from a drawn image would settle the arithmetic.
- JPEG with 12 bits or arithmetic coding, lossless JPEG.
- Exif keys beyond those in Scope, GPS, IPTC, maker notes and XMP: a JPEG with one tag each, its
  dictionary recorded whole.
- Use from several threads.

## Probe coverage

The compile probes exercise the named declarations and UIKit import visibility. Public
probes record the constant strings, enum values, supported identifiers, source identity,
container and image dictionaries, decoded image layout and drawn samples, thumbnail
creation and sizing, and incremental status transitions. The holdout set samples the
same source, property, decode, thumbnail and incremental-final behaviors with alternate
dimensions and encodings. Its full account is under `conformance/holdout/`.

Public probes now distinguish the embedded JPEG thumbnail from the full image by color,
with maximum sizes below and above the embedded dimensions. They cover conflicting Exif
resolution and dimensions, JPEG without JFIF, GIF without a global color map, and offset
GIF and WebP frames. Animation probes sample inside the middle patch, inside the final
patch, and outside both. Explicit APNG and GIF frame rectangles leave the middle patch
untouched by the last frame and exercise background and previous disposal. Translucent
APNG and WebP patches distinguish source and over blending. Odd JPEG and PNG dimensions
exercise subsampling rounding at factors 2, 4 and 8. Progressive JPEG and two-frame GIF
prefix probes cover every length, fresh and growing. The partial PNG cuts include complete
scanlines (all even rows for Adam7), and the JPEG cut is inside the entropy scan after
received bands. The committed goldens record these additions. The new coverage listed under
Unspecified awaits oracle observations.

## Target implementation

This baseline records simulator behavior for the future implementation.
U1 establishes that UIKit must expose ImageIO declarations, including
CGImageSource, through a UIKit-only import.
`UIKitImportTests.testImportImageIOResolvesOnTarget` passed with the target
frameworks built by `make build` during spec preparation and verifies the
explicit import. The UIKit-only target behavior is for the implementation item.
