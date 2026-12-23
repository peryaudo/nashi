<!-- SPDX-License-Identifier: Apache-2.0 -->
# ImageIO/ImageSource

Spec memo for `CGImageSource` reading PNG, JPEG, GIF and WebP data (PROMPT.md §7.6 step 2). Documentation summaries are in our own words. The public oracle goldens are committed. Observations below cite their probe names.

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
Of the update functions only `CGImageSourceUpdateData` is among the entries and declared;
`CGImageSourceUpdateDataProvider(_:_:_:)` stays undeclared, as that file says.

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
  `jpeg_signature` (2 bytes) gives nil type, count 0, status -4 and index
  status -5. `gif_signature` (6 bytes), `png_signature` (8 bytes) and
  `webp_signature` (12 bytes) give nil type, count 0, status -4 and index
  status -3. `jpeg_header` (20 bytes) gives public.mpo-image, count 0,
  both statuses 0, FileSize 20 and no image.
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
  `short_hint_png`, `short_hint_jpeg`, `short_hint_gif` and `short_hint_webp`
  each give nil type, count 0, status -4 and index status -5 for four bytes
  despite the hint.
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
  Ordinary RGB PNG has no DPI key. Both `properties_png_gray_trns` and
  `properties_png_rgb_trns` give HasAlpha true and Depth 8. In
  `decode_png_gray_trns`, the transparent samples retain gray 60 with
  alpha 0 in the 16-bit-per-pixel provider (alpha info 3); in
  `decode_png_rgb_trns` the keyed samples have four zero bytes with
  alpha info 1. Both draw those samples as transparent zero.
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
  WebP preserves each integer millisecond from 11 through 19
  (`properties_webp_sequence_11` through `_19`), placing the observed
  cutoff between 10 and 11 ms. APNG replaces
  0, 0.01, 0.02 and 0.049 by 0.05 (`properties_png_sequence_0`,
  `_10`, `_20`, `_49`), preserving the unclamped time. Thus the
  documented GIF/WebP minimum of 0.1 is a replacement for short delays,
  rather than a lower bound on all delays. In
  `properties_png_sequence_zero_denominator`, numerators 1 and 5 with
  denominator zero give unclamped 0.01 and 0.05 seconds, respectively,
  as with denominator 100; both clamped times are 0.05.
- U21. `sequence_loop_gif_{zero,one,three}` give 0, 2, 4;
  `gif_no_loop_extension` gives 1. The APNG and WebP loop series record
  the stored number. The loop count is in the container format dictionary.
- U22. The GIF and WebP offset-frame goldens show container CanvasPixelWidth,
  CanvasPixelHeight and FrameInfo, with DelayTime and UnclampedDelayTime
  in each frame-info entry. `properties_png_sequence_10` shows APNG
  FrameInfo with DelayTime alone; the individual image dictionary holds
  both times.
- U23. The `properties_png_cache_*` and `properties_png_rgb16_float_*`
  goldens preserve the baseline dictionaries with the options at creation
  or at copy time. The `properties_{png,jpeg}_odd_subsample_*` goldens
  retain 47 × 31 at source creation; only passing the factor to property
  copy changes PixelWidth and PixelHeight. Factor 2 gives 23 × 15 in
  `properties_png_odd_subsample_2`, and factor 4 gives 11 × 7 in
  `properties_jpeg_odd_subsample_4`. The container dictionary is unchanged.

### PNG and JPEG dictionaries

- U50. An image's dictionary holds PixelWidth, PixelHeight, Depth (the bits per
  sample of the file, 1 for `properties_png_mono` and 8 for a palette) and
  ColorModel. HasAlpha is present, and true, for gray with alpha, RGBA, a
  `tRNS` chunk (`properties_png_{gray,rgb}_trns`, `_palette_transparency`) and
  an animated PNG of RGB frames (`properties_png_sequence_10`). IsIndexed is
  present for an opaque palette (`properties_png_palette`) and absent for one
  with transparency. `{PNG}` always holds InterlaceType.
- U51. ProfileName of a JPEG without an ICC profile is `sRGB IEC61966-2.1`,
  `Generic Gray Gamma 2.2 Profile` or `Generic CMYK Profile` by its color model
  (`properties_jpeg`, `_gray`, `_cmyk`). `{JFIF}` holds JFIFVersion [1,0,1],
  DensityUnit and the densities, and IsProgressive only when true
  (`properties_jpeg_progressive`); a file without the marker has no `{JFIF}`.
- U52. JFIF density unit 1 gives DPI equal to the densities and unit 2 gives
  them times 2.54 in single precision; unit 0 gives no DPI
  (`properties_jpeg_density_0` to `_2`). A TIFF resolution in inches replaces
  the JFIF one (`properties_jpeg_conflicting_density`). PNG `pHYs` with unit 1
  gives X/YPixelsPerMeter and DPI rounded to whole dots, and with unit 0 gives
  PixelAspectRatio, Y over X (`properties_png_phys_70`, `_71`).
- U53. Exif IFD0 gives `{TIFF}` Orientation, XResolution, YResolution,
  ResolutionUnit and ImageDescription, the last copied to `{IPTC}`
  Caption/Abstract; the Exif IFD gives `{Exif}` ColorSpace, the two dimensions,
  ComponentsConfiguration, and ExifVersion "0232" as [2,3,2] and
  FlashPixVersion "0100" as [1,0] (`properties_jpeg_exif_thumbnail`). The
  orientation is also a top-level key, 0 and 9 reading as 1
  (`properties_jpeg_orientation_*`, `properties_png_orientation_*`, from
  `eXIf`). A dictionary without entries is absent.
- U54. `gAMA` 0.45455 names the sRGB profile (`properties_png_gama_69`), `cHRM`
  alone does not (`_chrm_72`), and an `sRGB` chunk gives sRGBIntent, the sRGB
  gamma and chromaticities and the name (`_srgb_73` to `_76`). An opaque
  palette without these chunks has the name too (`_palette`); other PNGs
  without them have none.
- U55. PNG text `Title`, `Author`, `Description`, `Copyright`, `Software`,
  `Disclaimer`, `Warning`, `Source` and `Comment` appear in `{PNG}` under these
  keys; `Creation Time` and an unknown keyword do not appear
  (`properties_png_text_77` to `_87`). Title is also `{IPTC}` ObjectName,
  Description `{IPTC}` Caption/Abstract, Copyright `{TIFF}` Copyright and
  Comment `{Exif}` UserComment. `iTXt` is read as UTF-8 (`_itxt_88`).
- U56. The dictionary of an image is empty when its header cannot be read: a
  PNG cut inside `IHDR`, with a wrong header CRC or a zero width
  (`png_header`, `png_wrong_header_crc`, `png_zero_width`) and a JPEG cut
  before its scan (`jpeg_middle`). A wrong CRC of the pixels does not matter
  (`png_wrong_pixel_crc`).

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
  the last frame first and then the middle frame. The `frame_order_*`
  probes compare independent sequential and last-first sources on identical
  bytes. The recorded layouts and samples agree between orders except
  for one last-frame provider byte (135 versus 134) in
  `frame_order_png_over`.
- U27. `apng_default_excluded` returns count 2, with (105,40,190)
  at index zero. The fixture's two fdAT frame payloads encode green
  (80,220,120) and then purple (105,40,190), so the recorded index-zero
  image is the second encoded animation frame. The probe does not record
  index one or the primary index.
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
  decoding for this fixture. The independently validated Exif fixture
  (complete IFD0, Exif IFD and IFD1, red 320 × 240 primary, blue 160 × 120
  thumbnail extracted byte-for-byte by Linux libexif) gives red 320 × 240
  in `thumbnail_jpeg_exif_absent` and red 80 × 60 in
  `thumbnail_jpeg_exif_absent_max_80`. The other
  `thumbnail_jpeg_exif_*` selection probes record all four make settings
  with maxima 80 and 240 and without a maximum.
  `properties_jpeg_exif_thumbnail` reports no thumbnail metadata in either
  dictionary; `thumbnail_jpeg_exif_without_primary_scan` returns nil
  thumbnail even though the primary image has a layout and transparent
  drawn samples. Thus neither fixture exposes its embedded thumbnail
  through these public queries.
- U35. `thumbnail_limit_*` gives 1 × 1 for limit 1, 7 × 5 for 7,
  12 × 8 for 12.5, and full 48 × 32 for 0, -1 and 64.
  `thumbnail_limit_string`, `_nan`, `_infinity` and
  `_negative_infinity` also give full size. The
  `thumbnail_limit_aspect_96_2_*` and `thumbnail_limit_aspect_2_96_*`
  probes return the requested long side (1, 8 or 24) and clamp the short
  side to 1.
- U36. `thumbnail_orientation_1_false` through `_8_true` record all
  eight orientations with transforming enabled and disabled. For 6 the
  false case is 32 × 21 with stored quadrant order, true is 21 × 32
  with the lower-left quadrant first and upper-left second.
  `thumbnail_orientation_*_omitted` matches the false case for orientations
  2–8. The unequal physical densities 2000/4000 in
  `thumbnail_png_phys_70_true` give 32 × 11 with transform versus 32 × 21
  without. The unitless ratio 2 yields 32 × 21 in both
  `thumbnail_png_phys_71_true` and `_false`.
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
  growing transitions. In `incremental_jpeg_fresh` lengths 5 through
  23 report public.mpo-image, count 0 and both statuses -1. At length
  24 the type becomes public.jpeg and count becomes 1.
  `incremental_jpeg_progressive_fresh` records the same type transition;
  `incremental_gif_fresh`, `incremental_gif_two_frame_fresh` and
  `incremental_webp_fresh` first recognize the type at 18 bytes.
  Their unrecognized prefixes from five bytes onward have index status -3.
- U40. All four `incremental_*_final` goldens change source status -1
  to 0 on finalizing the whole file.
- U41. All four `incremental_*_cut_final` records have both statuses 0
  for the tested cut, even with count zero in GIF and WebP. The
  `incremental_*_after_final` records test shorter updates after final;
  for example PNG remains complete with count 1. The separate
  `incremental_*_shorter` records test shorter updates before final.
  In `incremental_replace_format_before_final`, replacing full PNG with
  full JPEG retains public.png and count 1; status is -1, index status
  0, the frame dictionary is empty, the image is absent and FileSize
  reflects the replacement bytes. Finalizing sets status to 0.
  `incremental_replace_format_after_final` retains the complete PNG
  properties, count, statuses and image presence across both updates.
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

- U45. Every `incremental_options_*` record matches
  `incremental_options_nil_options` before feeding bytes, at a six-byte
  PNG prefix, at full data and at finalization. These inputs include
  empty options, correct/wrong/unknown/empty/numeric hints and an
  unknown option key.

### GIF and WebP frames

- U46. The `frame_composition_{gif,webp}_*`, `frame_order_{gif,webp}_*` and
  `later_frame_{gif,webp}` records are whole canvases, 8-bit sRGB RGBA, and do
  not depend on the order of the requests. Background disposal clears the
  frame's rectangle to transparent zero and previous disposal restores it. An
  over blend in WebP truncates the straight result: `frame_composition_webp_over`
  records (39,200,95) where the APNG probe records (40,200,95).
- U47. In the recorded GIFs the first frame, fully opaque, is `noneSkipLast`
  and every later frame has straight alpha (`last`), also when all its samples
  are opaque (`later_frame_gif`, `frame_composition_gif_*`,
  `frame_order_gif_*`).
- U48. A WebP image is `noneSkipLast` when the file declares no alpha
  (`decode_webp`, `later_frame_webp`, `frame_composition_webp_0`) and `last`
  when it does, the opaque first frame included (`decode_webp_translucent`,
  `frame_order_webp_source`).
- U49. `gif_header`, `gif_middle`, `webp_header`, `webp_middle` and
  `webp_short`, which lacks one byte, have count 0, both statuses 0 and no
  image. `gif_short`, without its trailer, and `gif_extra` and `webp_extra`,
  with bytes after the end, have one image.

### Incremental state, partial images and thumbnails

- U57. The type, once recognized, stays while later data is recognized as any
  type: `incremental_{jpeg,jpeg_progressive}_growing` keep `public.mpo-image`
  and count 0 at every length, and `incremental_replace_format_before_final`
  keeps `public.png`. Data that is not recognized drops it
  (`incremental_*_suffix`). A shorter update that is not final changes nothing
  observed (`incremental_*_shorter`). After an update with fewer than five
  bytes the status at index 0 is reading header (-2); before any update it is
  unexpected end (U38). Once a source that is not final has handed out an
  image, the status at that index is complete (`incremental_png_growing` from
  42 bytes, `incremental_gif_growing` from 217,
  `incremental_replace_format_before_final`), which the `_fresh` records, one
  new source per length, do not show.
- U58. While a source is not final, an RGB PNG without transparency has
  HasAlpha true (`incremental_options_*`, `full_frame` against `final_frame`).
- U59. A WebP source that is not final has no image, whole data included
  (`incremental_webp_{fresh,growing}`); its properties are present.
- U60. A GIF's LoopCount is 1 without the loop extension, 0 for a repeat count
  of 0, and the count plus one otherwise (`sequence_loop_gif_*`,
  `gif_no_loop_extension`). A frame has a `{GIF}` dictionary exactly when it
  has a graphic control extension (`properties_gif_sequence_0`,
  `gif_no_loop_extension`, `properties_gif`). The container's frame info lists
  every frame, a frame without one as a delay of 0 (shown as 0.1).
- U61. A GIF image's dictionary is the screen size, Depth 8, RGB, the sRGB
  ProfileName and, as its image, HasAlpha from the second frame on. The
  container is FileSize and `{GIF}`; FileSize alone for `gif_header`, cut in
  its color table, and nil for `gif_middle` and `gif_short`, which lack the
  trailer.
- U62. A WebP image's dictionary is the canvas size, Depth 8, RGB, HasAlpha
  when the file declares alpha, and `{WebP}` delays only in an animated file;
  there is no ProfileName. The container's `{WebP}` has the canvas size, the
  stored loop count (1 for a still image) and each frame's delays. A file
  missing bytes has canvas 0 x 0, loop count 0 and no frames
  (`webp_header`, `webp_middle`, `webp_short`).
- U63. An RGB PNG or JPEG image of a source that is not final has straight
  alpha (`last`), transparent zero where no row has arrived, and reads the
  source's later data through its provider (`partial_retained_*`). PNG has an
  image from the first `IDAT` chunk header (41 bytes), JPEG from the end of the
  first scan header (623 baseline, 237 progressive). A pixel of an early Adam7
  pass fills its block (`partial_retained_interlaced`). The image made once the
  source is final has the ordinary layout.
- U64. A thumbnail without scaling or turning that was asked for with "always"
  and no maximum is the image itself (`thumbnail_*_always`,
  `later_thumbnail_*`). Every other one is 8-bit sRGB with `noneSkipFirst` and
  rows padded to 16 bytes. A maximum of at least 1 is truncated to whole
  pixels and the short side rounds, to at least 1 (`thumbnail_limit_*`).
  Unequal DPI shrinks the denser axis under the transform
  (`thumbnail_png_phys_70_true`). With a maximum and both make options false
  the result is nil; without the options, or without a maximum, it is not
  (`thumbnail_jpeg_{embedded,exif}_{none,disabled}*`).
- U65. A JPEG file that ends with its first scan header has an image of the
  ordinary layout that draws nothing
  (`thumbnail_jpeg_exif_without_primary_scan`).

## Not probed

- Incremental sources: a shorter final update; a status at an index asked
  twice without an image request; partial images of gray, palette, 16-bit,
  RGBA, animated, CMYK or ICC inputs (the target gives what the ordinary
  decoder gives, or nil) and with a subsample factor; the samples of a partial
  progressive JPEG (the target shows none until the first scan is whole, then
  decodes what there is) and of a partly received JPEG row of blocks (left
  transparent); the dictionaries of a JPEG, gray or RGBA PNG that is not final.
  A probe recording provider rows and dictionaries of each at several cuts
  would settle them.
- Thumbnails of images with alpha (the target keeps it, `premultipliedFirst`),
  of gray, CMYK or 16-bit images, of a WebP with Exif orientation (not read,
  as its dictionary does not report it); one make option alone set to false
  with a maximum (the target makes the thumbnail); a maximum between 0 and 1
  (none) or above the size with "always" (the target redraws); a short side of
  exactly half a pixel (rounds up); unequal DPI without a maximum. A probe of
  each, with layout and provider bytes, would settle them.
- A GIF cut after its color table and before the first image, and the
  dictionaries of a GIF or WebP with an ICC profile.

- Memory use, decoding time, and when decoding happens: no public value shows it.
- Later changes to a source's mutable data beyond U12, which replaces the data before the first
  image is asked for: a change after `CGImageSourceUpdateData`, after an image was made, or of the
  length, and the count and status after any of them. The target reads a mutable object again at
  each use.
- A GIF whose first frame has transparent pixels or does not cover the screen
  (the target gives straight alpha), one whose first frame names a transparent
  color it does not use (opaque), and a later frame without a transparent color
  (straight alpha). Such files, with layout and samples of every frame, would
  settle them.
- An animated WebP that declares no alpha and leaves part of the canvas clear:
  the target gives straight alpha there. The color samples under a zero alpha
  in a WebP: the target keeps what libwebp decodes.
- A GIF with a color index outside its table, a frame or screen of zero size, or
  no color table: the target gives no image for that frame and the later ones.
- A GIF or animated WebP cut after some whole frames: the target counts the
  GIF's whole frames and no WebP frame. A file of two or three frames cut at
  each length would settle both.
- A GIF screen too large for memory.
- Images of thousands of pixels, and whether a decoder limits the size.
- Five-byte unrecognized data in a nonincremental source. The target uses
  statusUnknownType at five bytes, following the boundary in the fresh
  incremental prefix observations in U39. An ordinary source made from
  five zero bytes or five bytes of a PNG signature would settle type, count,
  source status and index status at this length.
- Recognition lengths for JPEG prefixes with different initial marker segments.
  U39 records the transition for baseline and progressive JFIF inputs. The
  target uses the observed lengths for JPEG signatures; prefix observations
  for JPEGs with other first markers and segment lengths would settle whether
  the type transition is determined by the marker layout.
- Primary index for a source with no recognized type (empty or unknown data). U8 and the
  separate-default APNG observations record zero for recognized formats, and [primary]
  specifies zero for non-HEIF formats. The target reports unimplemented for an unrecognized type.
- ICC profiles other than sRGB, and the color conversion they need. A profile file with a free license
  and samples from a drawn image would settle the arithmetic. Embed sRGB and Display P3 profiles
  in otherwise identical PNG and JPEG inputs and record the decoded color space, provider samples
  and drawn sRGB samples. The target presently recognizes the sRGB matrix and transfer curves and
  reports unimplemented for embedded profiles it cannot identify as sRGB.
  The same holds for a WebP's `ICCP` chunk and a GIF's `ICCRGBG1012`
  application extension; a GIF and a WebP with a Display P3 profile, with
  color space, provider and drawn samples, would settle whether each is
  applied.
- JPEG with 12 bits or arithmetic coding, lossless JPEG.
- Exif and TIFF tags beyond those of U53, GPS, IPTC records of the file, maker notes, XMP and
  JPEG comments; the target leaves them out. A JPEG with one tag or segment each, its dictionary
  recorded whole, would settle them.
- ProfileName with an embedded ICC profile (JPEG APP2, PNG `iCCP`) or a PNG `cICP` chunk; the
  target leaves it out. An sRGB and a Display P3 profile in a JPEG and a PNG would settle it.
- ProfileName of a PNG with another gamma than 0.45455, of a gray PNG with `sRGB` or `gAMA`, of
  `gAMA` with other chromaticities, and of a palette with `gAMA` or `cHRM` alone: the target leaves
  it out in the first three and names sRGB only where U54 does. One PNG each would settle them.
- `pHYs` 2835 and 1000 pixels per meter (rounding of DPI), a zero density, unit 0 with equal values,
  and another unit. A TIFF ResolutionUnit of 1 or 3 or none: the target gives no DPI from it. PNG
  `pHYs` against `eXIf` resolutions: the target prefers the latter.
- JFIF 1.00 and 1.02, and Exif versions other than 0232 and 0100: the target splits the digits as
  in U51 and U53. Orientations above 9: the target reads them as 1.
- `zTXt` and compressed `iTXt` (read, up to 8 000 000 bytes), a repeated keyword (the last wins),
  text after the image data (not read), `tIME` (no ModificationTime), and the source keys of a
  PNG `eXIf` against the same keys from text (`eXIf` wins).
- Depth of a palette of fewer than 8 bits (the target gives the file's), and the dictionaries of an
  animated PNG that is gray, indexed or has a separate default image (the delays follow the frame
  that the image at that index comes from; the container lists every animation frame).
- The subsample factor with a 16-bit or opaque indexed PNG, an animated PNG, or a factor larger
  than the image: the target keeps the size of the image that the factor gives.
- APNG with a separate default image followed by a partial second frame:
  sample outside that frame at indices zero and one with the preceding
  frame using each disposal operation. The target composites encoded
  frames through the mapped index as with an included default image.
- Use from several threads.
- The inverse transform of JPEG with several precisions of fixed point. In `jpeg_gray_ac_half_dc`,
  `_large`, `_negative` and `_positive`, a sample that differs from the rounded exact transform is
  above it, with exact fractions from about 0.427 rounding up, but equal fractions do not all round
  alike. The three transforms of libjpeg-turbo and fixed-point matrix, AAN and Loeffler variants
  were each compared with these records and `jpeg_gray_ac_unit`; none reproduces all five.
- APNG composition after earlier requests. In `frame_order_png_over`, frame 2 requested after
  frames 0 and 1 has one more red level than frame 2 requested first, at a sample its rectangle
  leaves untouched.
- The GenericCMYK to sRGB transform, the quantization of CMYK drawing, the scaled JPEG inverse
  transform and the PNG reduction filter. The table gives each probe that shows one of these or
  one of the two points above, and the list under it the observation that would settle the rule.

| Probe | Where (first difference) | Oracle records | Target gives | Observation that would settle the rule |
| --- | --- | --- | --- | --- |
| `frame_order_png_over` | `sequential_2_provider`, sample 5, red | 135 | 134 | A |
| `decode_jpeg_cmyk` | `image_drawn`, first sample | (0.733333, 0.27451, 0.282353, 1) | trap in `CGContext.draw(_:in:byTiling:)` | B and C |
| `jpeg_cmyk_conversion_ramps` | `rgb_0` | (1, 0.998662, 0.996269, 1) | trap in `CGColor.converted(to:intent:options:)` | B |
| `jpeg_cmyk_drawn_ramps` | `drawn`, first pixel | (255, 255, 254, 255) | trap in `CGContext.draw(_:in:byTiling:)` | B and C |
| `jpeg_gray_ac_half_dc` | row 0, byte 59 | 122 | 121 | D |
| `jpeg_gray_ac_large` | row 0, byte 8 | 106 | 105 | D |
| `jpeg_gray_ac_negative` | row 0, byte 38 | 130 | 129 | D |
| `jpeg_gray_ac_positive` | row 0, byte 33 | 130 | 129 | D |
| `subsample_jpeg_alternating_even_rows` | factor 2, row 0, byte 8 | 124 | 123 | E |
| `subsample_jpeg_alternating_odd_rows` | factor 2, row 0, byte 8 | 124 | 123 | E |
| `subsample_jpeg_gradient_even_rows` | factor 1, row 2, byte 32 | 65 | 66 | D, then E |
| `subsample_jpeg_gradient_odd_rows` | factor 1, row 0, byte 12 | 23 | 22 | D, then E |
| `subsample_jpeg_impulse_even_rows` | factor 1, row 1, byte 20 | 1 | 0 | D, then E |
| `subsample_jpeg_impulse_odd_rows` | factor 1, row 1, byte 20 | 1 | 0 | D, then E |
| `subsample_jpeg_odd_4` | `image_provider`, sample 0, red | 207 | 206 | E |
| `subsample_png_alternating_even_rows` | factor 16, row 0, byte 0 | 130 | 128 | F |
| `subsample_png_alternating_odd_rows` | factor 2, row 9, byte 1 | 127 | 128 | F |
| `subsample_png_gradient_even_rows` | factor 2, row 2, byte 42 | 118 | 117 | F |
| `subsample_png_gradient_odd_rows` | factor 2, row 7, byte 18 | 105 | 106 | F |
| `subsample_png_16` | `image_provider`, samples 0 and 1, blue | 80 and 86 | 79 and 87 | F |

- A, APNG composition after earlier requests: partial over frames of several
  colors and alphas, each index requested from a fresh source and after each
  shorter sequence of earlier indices.
- B, the CMYK transform: the ramps cover only some lines of a four-component
  space. A published rule or a freely licensed CMYK profile has to match every
  `rgb_n` record; conversions of mixed inputs away from the ramps would then
  test it. Sampling Apple's profile densely enough to replace it would copy an
  Apple asset (PROMPT.md §2.1.8), so no recording of that kind is asked for.
- C, the quantization of CMYK drawing: constant CMYK blocks whose converted
  components lie on either side of byte boundaries, converted and drawn.
- D, the full-scale inverse transform: grayscale blocks with one coefficient at
  many magnitudes and with two coefficients, including samples near 0 and 255.
- E, the scaled JPEG inverse transform: the D blocks in grayscale at factors 2,
  4 and 8, at even and odd dimensions, then the same blocks in one color
  component at a time.
- F, the PNG reduction filter: single impulses of several amplitudes at every
  position modulo the factor, edges included, in rows and in columns, at factors
  2 to 16, with widths and heights of mixed parity to separate the pass order.

## Follow-up oracle observations

- U24: `jpeg_ycbcr_rounding` uses a quality-100, 4:4:4 JPEG with
  constant 8 × 8 YCbCr blocks. The input values straddle fractional RGB
  rounding boundaries, combine positive and negative chroma offsets, and
  approach clipping at low and high luma. The probe records full visible
  provider rows without drawing. The twelve block samples in the golden
  are consistent with signed chroma offsets from 128 and seven fractional
  bits: add the rounded contributions 179 Cr / 128,
  (-44 Cb - 91 Cr) / 128 and 227 Cb / 128 to luma, respectively,
  then clamp each result to a byte. The controlled fixture and the earlier
  flat-quadrant RGB JPEG provider probes agree with this conversion.
- U26: `apng_over_rounding_rows` uses two successive over blends with full
  frame rectangles, several opaque and translucent backdrop colors and
  alpha values from zero through 255. Independent sources request the
  frames in forward and reverse order, recording full visible provider
  rows for each frame. Both access orders are identical in this fixture.
  For the recorded colors, the straight over result is obtained with
  foreground weight alpha times 255 and background weight destination
  alpha times (255 minus alpha). Divide the weighted straight colors by
  the sum of weights, truncating each result, and truncate the resulting
  alpha as the sum divided by 255. Round premultiplication when exposing
  the provider bytes. This reproduces every row of the follow-up fixture.
  The earlier partial-rectangle `frame_order_png_over` still records an
  access-order difference that the full-rectangle fixture does not reproduce.
- U29: `subsample_{png,jpeg}_{impulse,gradient,alternating}_{even,odd}_rows`
  record complete visible provider rows and layout at factors 1, 2, 3, 4,
  8 and 16. Factor 1 supplies the unscaled reference, including JPEG
  compression effects. The separate gradient channels vary horizontally and
  vertically. Impulses away from and at the center expose filter support,
  and alternating colors expose averaging and aliasing. Padding at the end
  of a provider row is excluded because it is not image content.
  All 12 goldens give the same sizes and bytes for factors 2 and 3.
  JPEG factors 8 and 16 coincide, while PNG factor 16 reduces further.
  The JPEG impulse rows at 2 and 4 exhibit ringing confined to the
  containing 8 by 8 coefficient block; an inverse transform retaining
  the lowest N by N coefficients, with N = 8 / factor, accounts for the
  observed shape. The older odd-dimension JPEG fixture with half-resolution
  chroma also responds to sampling the retained coefficients at the scaled
  component grid. Exact inverse-transform rounding remains unsettled.
  The PNG impulse rows show positive lobes beyond four scaled pixels.
  Odd-gradient horizontal rows span the full width, while their vertical
  rows advance by the integer factor. A separable five-lobe windowed-sinc
  candidate with clamped edges and rounded intermediate
  bytes is consistent with the support and most samples. The even and
  odd impulse rows agree with vertical-first and horizontal-first
  passes, respectively, for integral and fractional horizontal scaling;
  mixed even/odd dimensions would distinguish the two causes. The full
  rows do not establish its exact coefficients or quantization.
- Each ordinary PNG and JPEG decode fixture also has a separate
  `decode_*_provider` probe for layout, color space and the original
  provider sample coordinates, using Foundation Data. The original decode
  probes retain their drawn checks and now read the provider through Data.
  The additional numerical probes have no drawing dependency. Alternate
  fixtures cover conversion rounding, over composition and subsampling in
  the holdout set, whose coverage is recorded under `conformance/holdout/`.

## Additional follow-up oracle observations

- The legacy APNG frame and PNG/JPEG subsampling probes now read the same
  provider samples through Foundation Data. The existing layout, drawn
  pixel, frame order and source observations are retained, including
  `apng_default_excluded`, `frame_order_png_over`, `subsample_png_2` and
  `subsample_jpeg_odd_8`, with refreshed oracle records.
- U24 and U29: `jpeg_gray_ac_unit`, `jpeg_gray_ac_positive`,
  `jpeg_gray_ac_negative`, `jpeg_gray_ac_half_dc` and
  `jpeg_gray_ac_large` isolate full-resolution inverse-transform rounding
  from YCbCr conversion. Each is a baseline grayscale JPEG with unit
  quantization and 64 blocks in raster order. The first has DC only;
  block n has the same DC and one nonzero AC coefficient at zigzag
  position n, covering every frequency. The fixtures vary the sign
  and magnitude of the coefficient, including a half-integer DC offset
  and a negative DC offset. The probes record the full visible provider
  rows at native resolution, with stride padding excluded. Local fixture
  decoding independently verifies the encoded single-coefficient blocks.
  All five goldens record 64 × 64, 8 bits per component and pixel and a
  64-byte stride. The unit-coefficient fixture is uniformly 128. DC-only
  block zero is 129 with DC 4 and 128 with DC -4. The samples of block 37
  in the positive and negative fixtures include 130 where the mathematical
  inverse transform gives approximately 129.494 before rounding; the
  fixtures distinguish this rounding from chroma conversion. They do not
  establish the intermediate precision or rounding order of the inverse
  transform when several coefficients are nonzero.
- U24: the original `decode_jpeg_cmyk_provider` golden records
  kCGColorSpaceGenericCMYK and four provider samples. The new
  `jpeg_cmyk_conversion_ramps` uses that decoded color space for
  `CGColor.converted(to:intent:options:)` with default intent and sRGB.
  Inputs include each channel ramp on zero and nonzero CMYK baselines,
  equal-CMY ramps at two black levels, and the four original JPEG colors.
  The companion `jpeg_cmyk_drawn_ramps` decodes the same JPEG, records
  its layout, decode array and provider samples, and draws into an 8-bit
  premultiplied-last sRGB bitmap. Each sampled pixel is at the center of
  a constant 8 × 8 block. The two observations distinguish conversion
  arithmetic from JPEG provider representation and the bitmap drawing
  path. The sample values in the original provider golden complement
  the corresponding nominal CMYK fixture values; the new decode array
  and drawing observations establish how the image represents those values:
  `jpeg_cmyk_drawn_ramps` records [1,0,1,0,1,0,1,0] as its decode
  array and the complemented CMYK provider components, including
  [255,255,255,255] for no ink. The corresponding conversion golden gives
  [1,0.998662,0.996269,1] for no ink and
  [0.103641,0.099154,0.097529,1] for maximum K alone. Each ramp changes
  with the other three components, so the transform cannot be determined
  from four independent curves. Comparing the two goldens, 35 drawn channel
  bytes differ from directly rounding the converted sRGB components to
  bytes, by one or two levels. This leaves both the general four-channel
  transform and the drawing-specific quantization unresolved.
  Existing GenericCMYK conversion evidence is in
  CoreGraphics/ColorSpaces, I4 (`icc_color_roundtrip_cmyk`).
- Alternate grayscale coefficient and CMYK ramp fixtures cover the same
  behavior in the holdout set under `conformance/holdout/`.

## Further follow-up oracle observations

- U27: `apng_separate_default_one`, `apng_separate_default_two` and
  `apng_separate_default_three` use a separate RGB8 default IDAT without
  frame control, followed by one, two or three distinct, solid-color
  animation frames encoded in order as full-canvas source blends.
  `apng_default_excluded` records count 2 and the second animation frame
  at index zero. The new probes record count, primary index, layout and
  provider samples for every in-range index and the adjacent out-of-range
  index. Each index request uses a fresh source to isolate the mapping
  from the prior access order. The frame colors distinguish the default,
  first, second and third animation frames; local fixture decoding
  verifies their encoded order. The one-frame golden returns its only
  animation frame at index zero. In the two- and three-frame goldens,
  both index zero and index one return the second encoded animation
  frame, with index two returning the third in the three-frame case.
  Primary index is zero, count is the number of animation frames and
  an index equal to count returns nil in all three records. The target
  uses this index mapping when the default IDAT precedes the first fcTL.
- The legacy `float_rgb16_*`, `float_sixteen_*`,
  `option_kCGImageSourceShould*` and `later_frame_png` probes now use
  Foundation Data to read provider bytes, preserving the existing layout,
  color space, provider and drawn-pixel observations.
- U24: `jpeg_cmyk_adobe_marker` compares the same baseline CMYK JPEG
  with and without its Adobe APP14 marker. Only the marker is removed;
  component identifiers, quantization tables and encoded scan bytes are
  unchanged. The constant 8 × 8 input blocks include zero and full ink,
  individual C, M, Y and K channels and mixed colors. The probe records
  the nominal inputs, layout, color space, model, exact center provider
  samples and the public `CGImage.decode` array for both forms. The
  `jpeg_cmyk_drawn_ramps` golden records complemented provider components
  and a reversed decode array for the Adobe-marked JPEG. The new pair
  distinguishes marker-dependent inversion from a fixed component
  convention without depending on the drawing conversion. Both variants
  record the same GenericCMYK name and model, identical complemented
  provider components and the reversed decode array [1,0,1,0,1,0,1,0].
  The target therefore installs the reversed decode intervals for CMYK
  without requiring the Adobe marker.
- Alternate default-image APNG and marker comparison fixtures cover
  the same behaviors in the holdout set under `conformance/holdout/`.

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
received bands. The committed goldens record these additions. The committed goldens also record the follow-up coverage for U15, U20, U23, U26, U34–U36, U41 and U45.

## Target implementation

ImageIO uses the existing libpng and libjpeg-turbo dependencies (ADR-0251 and
ADR-0256) for PNG and JPEG decoding. U24–U25 establish the provider layouts:
RGB8 and RGB JPEG are RGBX, RGBA PNG is premultiplied, gray and gray-alpha
retain their samples, and 16-bit PNG samples are little-endian. Indexed PNG
retains its palette and CMYK JPEG retains its four components. The incremental
libpng reader can return complete received rows for a truncated ordinary PNG
(U32). APNG frame data uses the same decoder and composites on its canvas in
frame order (U26–U27).

U1 establishes UIKit import visibility. The target re-exports ImageIO from
UIKit. Source identity and default image caching follow U6 and U31; the status
and orientation raw representations follow U2 and U4.

`Properties.swift` builds the PNG and JPEG dictionaries (U50–U56): PNG chunks
are read there, JPEG markers through libjpeg-turbo, and the TIFF directories of
Exif data by a small reader that `UIImage`'s orientation shares. Image drawing for RGB, gray and indexed images uses the target bitmap
compositing path. CMYK color conversion remains unimplemented. These dependencies and the remaining image
source behaviors are recorded in the area's known-gaps file.

The initial public area judge reached its 200-build retry limit because
the target lacks CoreFoundation. The follow-up decode probes now use Data.
The target builds and the individual `source_png`, `source_jpeg`,
`decode_png`, `decode_jpeg`, `jpeg_ycbcr_rounding` and
`apng_over_rounding_rows` runs pass. The two enum reflection probes,
supported identifiers and UIKit import visibility passed their individual
target runs. The remaining precise failures are recorded in the known-gaps
file.

The final follow-up build passed. Of 57 individual public target runs, 42
passed, including all ordinary PNG and JPEG independent provider probes,
both source probes, the controlled JPEG and APNG rounding fixtures, both
PNG impulse row probes and ordinary decode drawing except CMYK. The remaining
ten exact subsampling row failures, four CoreFoundation build errors and
the CMYK drawing trap are named in the known-gaps file.


The subsequent follow-up adds the reversed decode interval for inverted
Adobe CMYK JPEGs and uses the mathematical inverse-transform path for
grayscale coefficients. Direct target readback of the CMYK ramp fixture
matches its layout, decode interval and first provider pixel. In 46
individual public runs, 36 passed. All 34 repaired legacy probes compiled,
with 30 passing. The new grayscale unit-coefficient probe and the five
JPEG regression probes passed. The exact four grayscale row failures,
two CMYK traps, two legacy APNG differences and two legacy subsampling
differences are named in the known-gaps file. The final build and four
individual regression reruns pass after clamping the inverse-transform
result before byte conversion.


The latest target build and 20 of 21 individual public runs passed. All
15 new and repaired probes passed, including the separate-default frame
mapping and identical CMYK decode metadata with or without an Adobe marker.
The previously failing `apng_default_excluded` passed. The retained
`frame_order_png_over` access-order difference is the only failure in
this selection.

The decode-on-target milestone takes the ordinary PNG and JPEG
implementation as recorded above. Animated PNG composition, CMYK drawing,
and exact PNG/JPEG subsampling and JPEG inverse-transform rounding remain
tracked in `docs/known-gaps/ImageIO/ImageSource.md`, together with the
CoreFoundation-importing probes and the remaining GIF, WebP, thumbnail,
GIF and WebP property and incremental operations. The area is registered in
`conformance/TARGET_AREAS.txt`.

GIF records are read with giflib and composed in `GIFAnimation.swift`; WebP
canvases come from libwebp's animation decoder in `WebPAnimation.swift`
(U46–U49). Both keep the last composed canvas and start over for an earlier
index. A recognized GIF or WebP with no image answers its source status at
index zero, and neither format is subsampled (U29).

Thumbnails are in `Thumbnail.swift` (U64), partial images in
`Incremental.swift` (U63) and the GIF and WebP dictionaries beside their
readers (U60–U62). This supersedes the lists above of operations that remain.

Not probed: option values reach the source as `NSNumber`, which converts to the type the source asks
for where the value is exact. A probe would give `kCGImageSourceSubsampleFactor` 2.0 and 2.5,
`kCGImageSourceShouldCache` and `kCGImageSourceCreateThumbnailWithTransform` 0 and 1, and
`kCGImageSourceThumbnailMaxPixelSize` `true`, and record the size of the image each call returns.
