<!-- SPDX-License-Identifier: Apache-2.0 -->
# ImageIO/ImageDestination

Spec memo for `CGImageDestination` writing PNG and JPEG (PROMPT.md §7.6 step 2, a baseline area
when written, before `Sources/ImageIO/ImageDestination.swift`). Documentation summaries are in our own words. The public oracle goldens are committed.
Observations below cite their probe names. What is cited from `ImageIO/ImageSource` is in the goldens of that area.

## Sources

Fetched 2026-12-19 from developer.apple.com (the JSON form of each reference page), at most one page
per second. `IO` is https://developer.apple.com/documentation/imageio.

| Tag | Page |
|---|---|
| [D] | IO/cgimagedestination |
| [data] | IO/cgimagedestinationcreatewithdata(_:_:_:_:) |
| [url] | IO/cgimagedestinationcreatewithurl(_:_:_:_:) |
| [add] | IO/cgimagedestinationaddimage(_:_:_:) |
| [from] | IO/cgimagedestinationaddimagefromsource(_:_:_:_:) |
| [set] | IO/cgimagedestinationsetproperties(_:_:) |
| [fin] | IO/cgimagedestinationfinalize(_:) |
| [types] | IO/cgimagedestinationcopytypeidentifiers() |
| [id] | IO/cgimagedestinationgettypeid() |
| [quality] | IO/kcgimagedestinationlossycompressionquality |
| [back] | IO/kcgimagedestinationbackgroundcolor |
| [date] | IO/kcgimagedestinationdatetime |
| [thumb] | IO/kcgimagedestinationembedthumbnail |
| [max] | IO/kcgimagedestinationimagemaxpixelsize |
| [share] | IO/kcgimagedestinationoptimizecolorforsharing |
| [orient] | IO/kcgimagedestinationorientation |
| [filter] | IO/png-image-properties, IO/kcgimagepropertypngcompressionfilter, IO/imageio_png_no_filters, and IO/imageio_png_filter_ followed by none, sub, up, avg and paeth |
| [mdata] | https://developer.apple.com/documentation/corefoundation/cfmutabledata |
| [guide] | https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/ImageIOGuide/ikpg_dest/ikpg_dest.html (archived Image I/O Programming Guide) |

## Scope

The 29 entries of `api-docs/ImageIO.json` with `"area": "ImageIO/ImageDestination"`:

- `CGImageDestination` with its two conformances and their three members, and nine functions:
  creation with data, with a data consumer (`CoreGraphics/LayersAndConsumers`) and with a URL, adding an image and an image of a source, setting properties,
  finalizing, the supported types, the type ID.
- Seven option keys: quality, background color, date and time, embedded thumbnail, maximum pixel
  size, color for sharing, orientation.
- `kCGImagePropertyPNGCompressionFilter` and the six filter constants.

`CFMutableData`, a name the signatures need, is declared in `Foundation` and has its entries in
`api-docs/Foundation.json`. Its members come from `CFData`, of `CoreGraphics/CGImage`.

How the entries were transcribed: signatures and availability are what each page states, and a
platform without a version is left out; `==`, `hash(into:)` and `hashValue` carry `requirementOf`
and the protocol's page. Every entry but the conformances has a compile probe of its own.

The property keys an image is written with are entries of `ImageIO/ImageSource`. What is left out,
and why, is in `docs/known-gaps/ImageIO/ImageDestination.md`.

## Documented behavior

Creation [data] [url] [D]
- A destination writes to mutable data or to a URL. The caller gives the type identifier of the file
  and how many images it will hold, thumbnails not counted. The options are reserved and are to be
  nil. The result is nil on an error; no page says which errors.
- Data already at the URL is overwritten.
- `CFMutableData` and `NSMutableData` may be used for each other [mdata].

Types [types] [id]
- The supported types are an array of uniform type identifiers. The type ID is the Core Foundation
  type number of the class.

Adding [add] [from] [guide]
- An image is added with an optional dictionary. It may hold image properties (those a source
  reports) and the option keys of this area.
- Adding more images than declared logs an error. No page says what becomes of the file.
- An image added from a source inherits the properties the source has. The dictionary adds to them or
  changes them; a null value removes one. The page speaks of NULL for an invalid index, though the
  function returns nothing (U16).
- Several images are added by repeated calls, in formats that hold several. The guide does this with
  PNG to write an animation: the loop count is in the PNG dictionary of the destination's properties,
  the delay in the PNG dictionary of each frame. Its listing passes keys and values in exchanged
  places, so it shows the intent and not working code.

Properties of the destination [set]
- The dictionary applies to all images of the destination. No page says how it combines with the
  dictionary of one image, nor whether it may be set after images were added.

Finalizing [fin]
- It writes everything and says whether that succeeded. The output is not valid before, and nothing
  can be added after.

Option keys
- Quality: a number from 0 (most compression) to 1 (lossless where the format can) [quality].
- Background color: used when the image has alpha and the format has none, as JPEG. The value is a
  `CGColor` without an alpha component; the default is white [back].
- Date and time: a string in the Exif or the ISO 8601 form, or data; it goes into the date fields of
  the metadata [date].
- Embedded thumbnail: a Boolean for JPEG and HEIF, false by default [thumb].
- Maximum pixel size: a number both sides have to fit in; without it the size is kept [max].
- Color for sharing: a Boolean, false by default; true converts the colors for older devices
  [share]. The page does not name the color space.
- Orientation: an integer from 1 to 8 with the Exif meaning [orient].
- PNG filter: a number, the bitwise OR of filter constants; other formats ignore it [filter]. The
  constants stand for no filtering at all and for the five filters a PNG row can have: none, left,
  above, average, Paeth.

## How the probes get inputs and record

- Images are made in the probe, as `CGImage` from a byte array through a data provider, in sRGB, 8
  bits per component unless the point asks for another layout. Use 48 by 32 pixels, four quadrants of
  different colors with unequal red, green and blue, as in `ImageIO/ImageSource`. Samples lie at least 4
  pixels from any color edge.
- The output is read back with `CGImageSource` from the written data. Every read-back records the
  type, count, container dictionary and each image's dictionary whole, recursively, under the key
  strings the dictionary holds.
- The size in bytes depends on the compressor and no documented rule gives it. Leave the value of
  `FileSize` out of the recorded dictionary and record only whether it equals the length of the
  data. Never record the encoded bytes or their number.
- PNG pixels are recorded as integers: the provider's bytes of one pixel per quadrant, and the bytes
  of the same pixels after drawing into an RGBA 8-bit `premultipliedLast` sRGB context. They are
  compared exactly.
- JPEG pixels are recorded with `.sample`, whose tolerance is 2/255 per component (PROMPT.md §7.3),
  after drawing into the same context. Provider bytes of a JPEG are not recorded as integers.
- Give the quality explicitly wherever JPEG pixels are recorded, except in the point on the default.
- Facts that the source does not report (row filters, chunks, JPEG markers) are read by a small parser
  in the probe that uses only the published PNG and JPEG formats.
- The text of a type ID is never recorded, only whether it is equal or different. Nothing a function
  logs is recorded.
- A file is written in the probe's temporary directory under a name of its own; its path is not
  recorded.
- Calls that may end the process (U12, U14, U15) stand alone in a probe each. Of a process that ended
  record only that, and the precondition.

## Oracle observations

Probe names refer to public goldens in `conformance/goldens/ImageIO/ImageDestination/`.
Families of names refer to the individual records for each input. The records retain
the complete dictionaries, layouts and samples.

### Names and values

- U1. All eight CFString keys have the spelling of their declared identifier, as
  recorded in the corresponding `value_kCGImageDestination*` and
  `value_kCGImagePropertyPNGCompressionFilter` records.
  The `value_IMAGEIO_PNG_*` records give NO_FILTERS 0, FILTER_NONE 8,
  FILTER_SUB 16, FILTER_UP 32, FILTER_AVG 64 and FILTER_PAETH 128.
- U2. `supported_types` records the following complete ordered list:
  public.jpeg, public.png, com.compuserve.gif, public.tiff, public.jpeg-2000,
  com.apple.atx, org.khronos.ktx, org.khronos.ktx2, org.khronos.astc,
  com.microsoft.dds, public.heic, public.heics, public.avif, com.microsoft.ico,
  com.microsoft.bmp, com.apple.icns, com.adobe.photoshop-image, com.adobe.pdf,
  com.truevision.tga-image, com.ilm.openexr-image, public.pbm, public.pvr.
  The list is unique, repeat calls agree, and com.adobe.pdf alone is write-only.
- U3. `reflected_names` gives __C.CGImageDestinationRef and __C.CFMutableDataRef.
- U4. `identity` gives self equality and equal self hashes; separate
  destinations on the same data compare unequal. The destination type ID
  matches CFGetTypeID and differs from the source type ID.

### Creation

- U5. The `create_type_*` records return a destination for public.png and
  public.jpeg. Unknown, empty, extension, uppercase, abstract and WebP
  identifiers all return nil.
- U6. `create_png_count_*` succeeds at 0, 1, 2 and -1; JPEG succeeds at
  0, 1 and -1 but fails at 2. Both `*_zero_no_image` finalize false with
  empty data and both `*_zero_one_image` finalize true with one image.
- U7. The `{png,jpeg}_option_{empty,unknown}` records give successful
  creation and the ordinary single-image read-back.
- U8. Both `*_nonempty` records show zero length immediately at creation
  and after adding, then successful finalization with a readable image.
- U9. `{png,jpeg}_url_new` creates the file only on finalize; the existing
  file stays present and its old prefix is gone by finalize (`*_url_existing`).
  Missing parent returns nil; non-file URL creates and finalizes true,
  but the file-existence checks remain false (`*_url_missing_parent`,
  `*_url_nonfile`).

### Adding and finalizing

- U10. `png_default` and `jpeg_default` finalize true with nonempty data,
  type public.png or public.jpeg, count 1 and both statuses 0.
  FileSize matches the data length; the remaining container dictionary is
  empty. Both frames have RGB, Depth 8, 48 × 32, ProfileName sRGB IEC61966-2.1,
  Exif ColorSpace 1 and dimensions 48 × 32, and layout [8,32,5].
  PNG has Gamma 0.45455, InterlaceType 0, sRGBIntent 0 and the eight
  chromaticities in the golden. JPEG has JFIFVersion [1,0,1], DensityUnit 0
  and densities 72/72. Neither reports top-level DPI or orientation.
  PNG provider and drawn samples are exactly (210,35,70,255), (40,180,90,255),
  (25,80,220,255), (230,170,35,255). JPEG's drawn samples correspond to
  (210,35,70,255), (40,180,91,255), (25,81,220,255), (230,171,35,255)
  in byte units, within 2/255 of the input.
- U11. Both `*_no_image` finalize false with empty data. `png_missing`
  finalizes true and reads one image despite declaring two; `jpeg_missing`
  fails creation.
- U12. Both `*_excess` finalize false with empty data and zero source images.
- U13. `png_sequence_2` and `png_sequence_3` return the frames in order.
  The two-frame container has canvas 48 × 32, LoopCount 0 and delay 0.1
  in each FrameInfo entry. Frames have HasAlpha true and both delay keys
  0.1; the second frame's sampled colors are the first frame's rotated
  quadrant sequence. `png_sequence_second_24` and `_64` finalize true
  but read only one 48 × 32 image. `jpeg_sequence_2` and `_3` fail creation.
- U14. Both `*_finalize_twice` return false on the second call and the
  data changes. The `*_finalize_twice_readback` records show empty data
  afterward, a shorter length, no preserved prefix and source status -4.
- U15. Both `*_after_final_{add,set}_readback` show unchanged data after
  the intervening call, followed by false on another finalize and empty
  data with source status -4.
- U16. The `png_to_{png,jpeg}_{minus,past}` records finalize false with
  zero source images for the invalid indices; both calls return.
- U17. All four `{png,jpeg}_to_{png,jpeg}_nil` records finalize true.
  sameProviderPixels is true for PNG-to-PNG, JPEG-to-PNG and JPEG-to-JPEG,
  false for PNG-to-JPEG. `jpeg_to_jpeg_quality` gives false at quality 0.1.
  Equality of decoded samples alone cannot establish byte-for-byte copying.
- U18. The `*_to_*_{nil,override,remove}` records retain inherited orientation
  6 and resolution 144/72 with nil, change orientation to 3 on override,
  and retain orientation 6 for the tested null removal. The PNG outputs
  retain title Original and author Author. The `*_to_*_resolution_*`
  and `*_to_*_nested_*` follow-ups retain both input and output dictionaries.
  Top-level DPI override to 300/150 changes PNG output DPI and pixels per
  meter, whereas JPEG-to-JPEG changes JFIF density and retains TIFF DPI
  144/72. Nested resolution override on JPEG-to-JPEG changes TIFF DPI to
  300/150 while retaining JFIF 144/72; nested removal drops TIFF resolution
  numbers and top-level DPI but retains its other keys. PNG-to-JPEG and
  outputs to PNG retain inherited TIFF resolution for those nested changes.
  These observed null cases qualify [from]'s stated removal behavior.
- U19. Both `*_context_mutation` give the read-back color of the image made
  before the context was changed, PNG (51,179,77,255), JPEG approximately (51,179,78,255).
  Both `*_mutable_provider_after_add` records show the provider changing
  from (30,90,180,255) to (195,45,105,255) between add and finalize.
  The PNG read-back equals the changed color and JPEG gives
  approximately (195,46,106,255), establishing capture after add.

### Properties

- U20. Every `{png,jpeg}_{property,option}_orientation_0` through
  `_9` and the corresponding `_dpi` records omit orientation; the
  conflict records do likewise. Their untyped literals combine orientation
  and quality 1.0, allowing Swift to infer floating-point values. With DPI
  the TIFF dictionary contains resolution only. The
  `*_tiff_orientation_without_dpi` records return orientation 6 both at top
  level and in TIFF, even without DPI. The input read-back of
  `png_to_png_resolution_remove` also records both orientation tags for a
  top-level integer orientation, with resolution and PNG text metadata.
  The explicit integer matrix `{png,jpeg}_property_orientation_0_dpi_int`
  through `_9_dpi_int` reports orientation 1 for 0 and 9, and preserves
  1 through 8, both at top level and in TIFF. The corresponding
  `*_option_orientation_*_dpi_int` records omit orientation for all ten
  inputs. The `*_orientation_conflict_dpi_int` records give 3, the value
  of the property key, despite the destination option value 6.
  Both `*_property_orientation_6_int` records preserve 6 without DPI;
  both `*_option_orientation_6_int` records omit it. In the explicit
  `*_orientation_6_dpi_double` and `*_dpi_double_png_metadata` records,
  neither key produces orientation. Adding PNG text metadata to the
  integer-6 cases retains the same distinction between the property and
  option keys (`*_orientation_6_dpi_int_png_metadata`). All these records
  preserve 48 × 32 and the original quadrant order. The simulator thus
  ignores the tested destination orientation option despite [orient].
- U21. Both `*_dpi_72_72`, `_144_144`, `_300_150` preserve both DPI
  values and write TIFF ResolutionUnit 2. `*_dpi_144_None` omits DPI
  and TIFF. The PNG 300/150 record gives 11811/5906 pixels per meter.
- U22. `png_text_ascii` and `png_text_unicode` retain Author, Copyright,
  Description, Software and Title (Example or Café 東京), and TIFF
  Copyright. Exif UserComment preserves the comment. The PNG dictionary
  omits Comment, CreationTime and ModificationTime. IPTC Byline, Caption/Abstract,
  CopyrightNotice and ObjectName also contain the same input text (Byline
  is an array). `png_text_distinct_values` establishes the mapping:
  PNG Comment becomes Exif UserComment, Author becomes IPTC Byline,
  Description becomes IPTC Caption/Abstract, Copyright becomes both
  IPTC CopyrightNotice and TIFF Copyright, and Title becomes IPTC
  ObjectName. Software appears in PNG alone. Creation and modification
  times are absent from the complete read-back. `png_physical` gives Gamma
  0.5, chromaticities as in the default, InterlaceType 1 (also header byte 1), Calibrated RGB Colorspace,
  no sRGBIntent and no pixels-per-meter keys. Provider colors remain
  the originals but drawn colors change (first pixel 215,37,78,255).
- U23. `jpeg_jfif_false` and `jpeg_jfif_true` both give JFIF density
  72/72 and unit 0 despite the supplied 150/300 and unit 1; true adds IsProgressive and frame marker 194, false
  gives marker 192.
- U24. Both `*_tiff_exif` records report TIFF orientation 6, resolution
  144/72 and unit 2; Exif dimensions are the actual 48 × 32.
  JPEG JFIF density remains 72/72. Consult the complete dictionaries
  for the tested metadata.
- U25. Both `*_wrong_dimensions` return the actual RGB 48 × 32 image.
- U26. `png_wrong_properties` finalizes false with empty data, while
  `jpeg_wrong_properties` finalizes true with ordinary read-back. Both
  `*_invalid_string_dpi` and `*_invalid_unknown_property` finalize true
  with default read-back. `png_invalid_numeric_png_dictionary` finalizes
  false with empty data, while `jpeg_invalid_numeric_png_dictionary`
  finalizes true with default read-back.
- U27. `png_animation_loop_{0,1,3}`, `png_animation_frame_loop`,
  `png_animation_destination_delay` and `png_animation_unclamped`
  give container LoopCount 0, 1 and 3 for the respective destination values,
  0 for a frame-only loop count and 3 for the destination-delay and
  unclamped variants. Delays of 0.02, 0.1 and 0.5 read as 0.05, 0.1
  and 0.5 with the original unclamped times, including for the unclamped
  key. The 0.1 destination-only delay in `png_animation_destination_delay`
  agrees with the default. `png_set_twice_animation_loop_then_delay`
  supplies 0.5 on the destination and still returns 0.1 for all frames,
  establishing that the tested destination delay is ignored.
- U28. In both `*_set_before_dpi` and `*_set_after_dpi`, the output
  DPI is 300/150 (the image's value). `*_set_nil_dpi` and
  `*_set_twice_dpi` omit DPI. Neither frame in
  `png_sequence_destination_dpi` reports DPI or orientation despite
  the destination dictionary. The gradient JPEG
  `jpeg_set_quality_conflict_{before,after}` records agree: destination-only
  quality 0.5 matches the default encoding, while conflicting image quality
  1.0 matches the image-only quality 1.0 encoding. The tested destination
  properties do not propagate these options in those observations, qualifying [set]. The
  `png_set_twice_animation_*` records show LoopCount 0 for loop then delay,
  3 for delay then loop, and 1 for loop and delay then loop. All three
  records give frame delays of 0.1 even when the destination supplies 0.5.
  The second PNG dictionary replaces the first. The
  `png_set_animation_loop_then_{nil,empty,different_key}` records also
  give LoopCount 0 after setting loop count 3, whether the next setter
  receives nil, an empty dictionary or only DPI keys. This establishes
  replacement of the destination dictionary for these inputs.
  `png_set_animation_loop_before_images` gives LoopCount 3, while
  `png_set_animation_loop_after_images` gives 0 for the same setter value
  applied after adding all three images. These records give 0.1 for each
  frame delay.

### JPEG quality

`Tests/JPEGTablesApp/recorded-launch.json` records the frame header and the `DQT` tables of the files
that `CGImageDestination` and `UIImage.jpegData(compressionQuality:)` write, at every hundredth from
0 to 1, at 0.001, 0.005, 0.015, 0.125, 0.495, 0.505, 0.995 and 0.999, and without a quality
(ImageIO). The inputs are a 48 x 32 image of flat quadrants and, at some qualities, a 640 x 480 and a
17 x 9 pattern, a 1 x 1 image and a gray image.

- Each entry of the two tables at quality q is its entry at quality 0 divided by `1 + 32q^3`, rounded
  to the nearest integer. This gives every recorded table below 0.995.
- From 0 to 0.99 the frame is 4:2:0. At 0.995, 0.999 and 1 it is 4:4:4 and every entry is 1, which
  the formula does not give.
- Without a quality the file has the tables and sampling of 0.75.
- The two interfaces agree at every quality, and the tables do not depend on the image. A gray image
  has the first table only.

`jpeg_tables_by_quality` shows the same rule at 0.991 to 0.994: the tables are those of 0.99,
4:2:0.

`jpeg_tables_cmyk_and_thumbnail` and the recording show that a CMYK JPEG numbers its components 1 to
4, none subsampled, the first on the first table and the others on the second. The two interfaces
agree, and a 48 x 32 image of one color and a 321 x 243 pattern have the same tables.

- A CMYK table's entry is its entry at quality 0 times a percentage, rounded. The percentage does not
  follow the formula: it stays the same over a range of qualities and then steps down, from 100 (0 to
  0.10) through 20 (0.50 and 0.51) and 7 (0.75 to 0.78) to 4 (0.91 to 0.99). The recording gives it
  at every hundredth, in 53 steps; `nashi_jpeg_cmyk_steps` in `Sources/ImageIO/Codecs/encode.h`
  holds them.
- From 0.995 every entry is 1.

### Embedded thumbnail

With `kCGImageDestinationEmbedThumbnail` the recording shows these, for images from 48 x 32 to
1280 x 960 of flat quadrants and of a pattern.

- The thumbnail's longer side is 160, also for a smaller image; the other side is in proportion,
  rounded down (48 x 32 gives 160 x 106, 321 x 100 gives 160 x 49).
- It is coded 4:2:0 with the tables of quality 0.5, whatever the file's quality.
- Some files have none: the pattern at 160 x 120, 200 x 150, 240 x 320 and most larger sizes. The
  pattern at 48 x 32, 161 x 120, 321 x 100, 640 x 100 and 100 x 640 and every flat image have one.

### Options

- U29. `jpeg_quality_comparison` records increasing sizes for 0, 0.5, 1.
  The default matches none of these. The negative and above-one comparisons
  use candidates 0, 1 and default: -1 matches 0 and 2 matches 1
  for the tested gradient. The `jpeg_quality_*` records give the sampled
  colors at each quality; `png_quality_*` preserve the ordinary pixels.
- U30. `jpeg_alpha_default` and `jpeg_alpha_alpha` give white for
  fully transparent pixels and approximately (148,217,171) for the
  half-transparent green. `jpeg_alpha_rgb` gives approximately
  (61,169,213) for transparent and (50,175,153) for half-transparent;
  the gray case gives (121,121,121) and (80,152,105). The four
  `png_alpha_*` cases retain alpha, with half-transparent drawn
  (20,90,45,128) and transparent (0,0,0,0).
- U31. Both `*_max_*` series give 24 × 16, 7 × 4, 1 × 1, 48 × 32
  and 100 × 66 for positive limits 24, 7, 1, 48, 100 respectively;
  0 and -1 preserve 48 × 32. The portrait case gives 16 × 24.
  Thus this differs from the thumbnail limit rule in ImageSource:
  the tested positive limit can enlarge and the short side can round down.
- U32. `jpeg_thumbnail_true` identifies an embedded JPEG size 160 × 120
  for a 640 × 480 image. False and absent record nil embeddedSize.
  The two `png_thumbnail_*` records give the ordinary 640 × 480 read-back.
- U33. Both `*_sharing_p3_false` preserve Display P3, whereas
  `*_sharing_p3_true` give sRGB IEC61966-2.1. Both sRGB cases preserve
  that profile; the samples in these records show the drawn colors.
- U34. All eight `{png,jpeg}_date_*` records give the ordinary
  dictionaries without date fields for the Exif, ISO-local, ISO-zoned
  and invalid strings. This differs from [date]'s described metadata effect.
- U35. All `png_filter_*_top` records match default encoded data.
  Nested none, sub, up, avg and Paeth differ from default; nested
  sub|up and zero (including NO_FILTERS) match default. The pixels
  remain the same. These records compare encoded data equality,
  without identifying individual row filters.

### Layouts and flat colors

- U36. The `{png,jpeg}_layout_*` records all finalize successfully and
  include the per-layout depth, color model, profile and drawn samples;
  PNG also records provider bytes. PNG CMYK becomes sRGB, JPEG CMYK
  retains Generic CMYK Profile. Gray PNG has no profile name, while
  JPEG gray and both masks report Generic Gray Gamma 2.2 Profile.
  P3 retains Display P3 in both formats. PNG RGB16 retains 16 bits per
  component and 48 bits per pixel; JPEG RGB16 gives 8 bits and 32 bits per
  pixel. PNG premultiplied first and last give [8,32,1] and second-quadrant
  provider/drawn bytes [90,30,55,128]; gray-alpha gives [8,16,3], provider
  [143,128] and drawn [72,72,72,128]. The `png_alpha_*` records
  give exact premultiplied samples for the transparent regions. Both
  `*_layout_straight_last_half_alpha` finalize successfully and return
  48 × 32, RGB depth 8 with sRGB IEC61966-2.1. PNG has HasAlpha true
  and layout [8,32,1], while JPEG omits HasAlpha and has layout [8,32,5].
  The PNG provider and drawn bytes agree at [95,33,54,127], [22,92,46,128],
  [13,41,111,128], [115,85,17,127]. The JPEG draws opaque samples
  approximately (223,161,182), (150,219,173), (140,168,239),
  (243,212,145), consistent with blending against white.
- U37. `jpeg_flat_{black,white,red,green,blue}` give respectively
  (0,0,0), (255,255,255), (254,0,0), (0,255,1), (0,0,254) in byte
  units, with opaque alpha. The quadrant sample records are
  `jpeg_quality_1_0` and `jpeg_default`. The `{png,jpeg}_size_1_1`
  and `_17_9` records finalize true with the requested size and
  record the flat samples. The JPEG comparison uses 2/255 tolerance.

## Choices of the implementation

Nothing above decides these; each is the writer's own.

- A JPEG quality that is NaN counts as none here (as 1 in `UIImage.jpegData`, UIImage memo U34). The
  image gets an embedded thumbnail whatever it shows, which the oracle does not do ("Embedded
  thumbnail"). A CMYK quality between two hundredths takes the lower one's tables.
- Resizing to a maximum pixel size takes the sample at the start of each new pixel; `png_max_1`
  records the first quadrant's color for a size of 1.
- Every file gets Exif with the two dimensions, and ColorSpace 1 for sRGB and device RGB (U10, U36).
- Author and Copyright of a PNG file are IPTC records in the Exif tag IPTC-NAA (33723) of its `eXIf`
  chunk, which the source reads back; a JPEG keeps them in APP13 (U22). The oracle's carrier is not
  observed. Exif Artist is written only beside a resolution or its unit (U18, U22).
- Display P3 is named by a `cICP` chunk in PNG and by a matrix profile computed from the P3 primaries
  in JPEG (U33, U36). `kCGImageDestinationOptimizeColorForSharing` converts to sRGB and clips.
- A background color with an alpha below one is ignored (U30).
- A count of zero or less sets no limit (U6 adds one image only).
- From a source: orientation, resolution, the PNG text entries and progressive coding are taken over,
  read from PNG chunks, Exif, JFIF and IPTC; anything else traps, as do an animated PNG and a source
  of any other type. A PNG's sRGB calibration goes on as
  gamma and chromaticities without the `sRGB` chunk, and a null PNG dictionary removes it (U18:
  `png_to_png_nil`, `_override`, `_remove`). The options do not replace a Title, Author, Copyright or
  Description the source has (`png_to_png_override`, `jpeg_to_png_override`). A JPEG copied to JPEG keeps its
  coefficients unless a quality, a maximum pixel size, a thumbnail or colors for sharing are asked for
  (U17). A null removes
  its value (U18); of the PNG dictionary see above.

## Not probed

- Encoded size and bytes, time and memory. No page states them, and they change with the compressor.
- Other formats of the supported list, HEIC among them: one image each with its read-back.
- Images of thousands of pixels: one large flat image with its read-back.
- Use from several threads.
- Output that cannot be written for lack of space or rights: a destination on a read-only place in
  the sandbox.
- The resampling filter of a maximum pixel size: a gradient at sizes below and above the image's.
- Two and more images with a count of 0 or -1, in both formats.
- A maximum pixel size or image side above 65500, which finalizes false here.
- Images whose sizes differ after the second, or whose layouts differ, in one PNG sequence.
- Images of one size in sRGB and Display P3 in one PNG sequence: the colors of the later frames. Here
  their samples are written under the first frame's color space.
- A loop count set between the first and the second image.
- The sample depth of a 16-bit frame in a PNG sequence, which traps here.
- JPEG qualities between 0.994 and 0.995: where the tables become all 1 and the subsampling ends.
  Here that is at 0.995.
- CMYK qualities between two hundredths, above all where the percentage steps.
- Which images get an embedded thumbnail: what limit drops it. Images of growing detail at
  160 x 120 and 640 x 480, with the byte length of each thumbnail that is embedded, would settle it.
- The coded data of a JPEG: with the recorded tables and sampling, decoded samples at qualities 0 and
  0.1 still differ by more than 2/255, and the oracle's file is longer (known gaps). The marker
  segments with their lengths and the bytes of the scan would show what differs.
- Adding from a source that has orientation and resolution with a null value for the whole TIFF,
  JFIF or Exif dictionary. U18 covers null for a property and for nested resolution keys only.
- What a source's GPS, XMP and camera entries become in the written file.
- A frame of an animated PNG, GIF or WebP source added to a destination: the read-back of the written
  file, its delays among them. These trap here.
- A Display P3 JPEG source added to JPEG with color for sharing: the read-back profile and samples.
- A PNG with an Author or a Copyright text and no IPTC records, added from a source with another value
  for that key.
- What the oracle's file holds for an image mask (`png_layout_mask` names a gray profile,
  `png_layout_gray_alpha` does not): the chunk types and the `iCCP`, `gAMA` and `cHRM` bodies of the
  written PNG.
- What the oracle's PNG carries the IPTC Byline and CopyrightNotice in: the chunk types and text
  keywords of a PNG written with an Author and a Copyright text.
- A floating-point orientation given with an explicit type, other than 6 (`_double` probes).

The item that brings the area to the target adds and changes no probe, so these points stay open for a
probe item. Until the oracle answers them, what the writer does there is its own choice (above) and
is not shown to match.

## Probe coverage

The holdout covers ordinary PNG and JPEG read-back, sequences and missing frames, empty
options and initially nonempty data, orientation (including conflicting keys), resolution,
maximum size, date, sharing color space, contradictory dimensions, destination properties,
quality, alpha background, small images, TIFF/Exif, context mutation, PNG animation, filters
and text, JPEG JFIF, and adding from a source. It uses different quadrant colors and image
sizes from the public observations where applicable. The public observations above are from the committed oracle goldens.

The U19 public mutable-provider probes use an `NSMutableData` backing store and
sample the provider before and after mutating it between add and finalize. This
also distinguishes a provider that copied the input from a destination that
captured the pixels on add. The input technique follows the oracle observation in
`CoreGraphics/CGImage/provider_mutable_false`.

For U26 the three invalid property inputs are now tested independently in both
formats. For U36 the straight-last probes use odd RGB values with alpha 127 or
128 throughout the four quadrants. These complement the existing alpha background
probes, whose PNG and JPEG oracle results already demonstrate straight-alpha input.

The follow-up U20 and U22 probes distinguish integer and floating-point
orientation values and identify the origins of derived text metadata.
The U28 animation probes distinguish destination dictionary replacement
from merging and the effect of setting the loop count before and after
adding images. Their committed goldens are cited in the observations above.

A literal cast to `CFDictionary` takes its types from the bridge with `NSDictionary`, so an integer
beside a floating-point value is a `Double` (ADR-0306). The loop count of an animated PNG counts as a
`Double` too: `png_animation_destination_delay` sets 3 beside a delay of 0.1 and reads back 3.

Not probed: a loop count that is not whole, not finite or outside `Int` is ignored; a probe would set
2.5, NaN and 1e30 and read the container's `LoopCount`.
