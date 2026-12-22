<!-- SPDX-License-Identifier: Apache-2.0 -->
# ImageIO/ImageSource

The public probes that do not pass on the target, by what they wait for. PNG and JPEG
property dictionaries (memo U50–U56) match their goldens, apart from the incremental
records below.

## Reflected class names

`class_reflection` records `__C.CGImageSourceRef` and `__C.CFArrayRef`; the target gives
`ImageIO.CGImageSource` and `Swift.Array<Swift.AnyHashable>`.

## Mutable data

`mutable_data_ownership` waits for the mutable `CFData` bridge (ADR-0266,
`CoreFoundation/TypesTrial`): the oracle draws the data as changed after the source was
made, (90, 220, 40) in all four samples; the target draws the first data.

## Incremental loading of PNG and JPEG

| Probes | Oracle records | Target gives |
| --- | --- | --- |
| `incremental_{png,jpeg,jpeg_progressive}_{fresh,growing}` | index status -2 for 0 to 4 bytes | -5 |
| `incremental_{png,jpeg,jpeg_progressive}_fresh`, `incremental_png_growing` | an image for partial data (PNG from 41 bytes, JPEG from 623, progressive from 237) | no image up to 84, 711 and 588 bytes |
| `incremental_png_growing` | index status 0 from 42 bytes | -1 |
| `incremental_{jpeg,jpeg_progressive}_growing` | `public.mpo-image`, count 0, no properties from 24 bytes on | `public.jpeg`, count 1, properties |
| `incremental_{jpeg,jpeg_progressive}_growing` | no image for the last partial lengths | an image from 712 and from 240 bytes |
| `incremental_options_*` | the dictionary of the full data, fed incrementally, has HasAlpha true for an RGB PNG | no HasAlpha |
| `incremental_replace_format_before_final` | HasAlpha as above; after full JPEG data replaces the PNG: type `public.png`, index status 0, an empty dictionary, no image | no HasAlpha; type `public.jpeg`, index status -1, the JPEG's dictionary and image |
| `incremental_png_shorter` | type public.png, count 1, status -1, index status -1 | type nil, count 0, status -4, index status -3 |
| `incremental_jpeg_shorter` | type public.jpeg, count 1 | type public.mpo-image, count 0 |
| `partial_retained_interlaced` | partial layout with alpha info 3 | alpha info 5 |
| `partial_retained_png`, `partial_retained_jpeg` | transparent samples where data is missing; the JPEG has a partial image | differing samples; no partial JPEG image |

## PNG and JPEG property inputs without a probe

Open, not verified against the oracle: review findings on
`CGImageSourceCopyProperties` and `CGImageSourceCopyPropertiesAtIndex`. No golden
decides these inputs, so what is said of the target comes from the review and the
memo's Not probed list. Each needs a new probe.

- ProfileName with an embedded profile: the whole dictionary of a JPEG (APP2) and a
  PNG (`iCCP`), each with sRGB and with Display P3, and of a PNG with `cICP`. The
  target omits ProfileName for all of these.
- PNG ProfileName with `gAMA` 1.0, on a gray PNG with `sRGB` and with `gAMA` 0.45455,
  with `gAMA` 0.45455 and non-sRGB `cHRM`, and on a palette PNG with `gAMA` or `cHRM`
  alone.
- DPIWidth, DPIHeight and `{PNG}` for `pHYs` of 2835 and 1000 pixels per meter, zero
  density, unit 0 with equal values and unit 2; TIFF ResolutionUnit 1, 3 and absent;
  a PNG whose `pHYs` and `eXIf` resolutions disagree.
- `{JFIF}` JFIFVersion for JFIF 1.00 and 1.02; `{Exif}` ExifVersion and
  FlashPixVersion for 0220, 0231 and 0110; Orientation for Exif values 10 and 65535.
- Whole dictionaries of a JPEG with Make, Model, DateTime, Software, Copyright,
  ExposureTime, FNumber and UserComment, of a JPEG with a COM segment, and of a PNG
  with `zTXt`, compressed `iTXt`, a repeated keyword, text after `IDAT` and `tIME`.
  The target omits the tags and text no golden records, except `zTXt` and compressed
  `iTXt`, which it reads.
- Dictionaries of a 4-bit palette PNG; of a gray APNG, an indexed APNG and an APNG
  with a separate default image; and of a 16-bit PNG, an opaque palette PNG and an
  APNG with `kCGImageSourceSubsampleFactor` 2.

## GIF and WebP

GIF and WebP sources open, count and decode (memo U46–U49). Their property dictionaries
are not implemented: these probes trap in `CGImageSourceCopyProperties` or
`CGImageSourceCopyPropertiesAtIndex` where the goldens record the dictionaries.

`gif_extra`, `gif_header`, `gif_middle`, `gif_no_loop_extension`, `gif_short`, `properties_gif`,
`properties_gif_local_color_map`, `properties_gif_offset_frame`, `properties_gif_sequence_0`,
`properties_gif_sequence_10`, `properties_gif_sequence_100`, `properties_gif_sequence_110`,
`properties_gif_sequence_20`, `properties_gif_sequence_49`, `properties_gif_sequence_50`,
`properties_gif_sequence_500`, `properties_gif_sequence_51`, `properties_gif_sequence_90`,
`properties_gif_sequence_99`, `properties_webp`, `properties_webp_lossy`,
`properties_webp_offset_frame`, `properties_webp_sequence_0`, `properties_webp_sequence_10`,
`properties_webp_sequence_100`, `properties_webp_sequence_11`, `properties_webp_sequence_110`,
`properties_webp_sequence_12`, `properties_webp_sequence_13`, `properties_webp_sequence_14`,
`properties_webp_sequence_15`, `properties_webp_sequence_16`, `properties_webp_sequence_17`,
`properties_webp_sequence_18`, `properties_webp_sequence_19`, `properties_webp_sequence_20`,
`properties_webp_sequence_49`, `properties_webp_sequence_50`, `properties_webp_sequence_500`,
`properties_webp_sequence_51`, `properties_webp_sequence_90`, `properties_webp_sequence_99`,
`properties_webp_translucent`, `sequence_loop_gif_one`, `sequence_loop_gif_three`,
`sequence_loop_gif_zero`, `sequence_loop_webp_one`, `sequence_loop_webp_three`,
`sequence_loop_webp_zero`, `webp_extra`, `webp_header`, `webp_middle`, `webp_short`.

These incremental probes trap in the same way where the goldens record whether the
dictionary and the image are present for each length:

`incremental_gif_fresh`, `incremental_gif_growing`, `incremental_gif_two_frame_fresh`,
`incremental_gif_two_frame_growing`, `incremental_webp_fresh`, `incremental_webp_growing`.

| Probe | Oracle records | Target gives |
| --- | --- | --- |
| `incremental_gif_shorter` | type com.compuserve.gif, count 1, status -1, index status -1 | type nil, count 0, status -4, index status -3 |
| `incremental_webp_shorter` | type org.webmproject.webp, count 1, status -1, index status -1 | type nil, count 0, status -4, index status -3 |

An ICC profile other than sRGB in a WebP (`ICCP` chunk) or a GIF (`ICCRGBG1012`
extension) traps when an image is asked for. The memo's "Not probed" list names the GIF
and WebP inputs for which no golden decides the target's answer.

## Thumbnails

The goldens record a thumbnail's layout and samples, or nil; the target traps in
`CGImageSourceCreateThumbnailAtIndex`.

`later_thumbnail_gif`, `later_thumbnail_png`, `later_thumbnail_webp`, `thumbnail_gif_absent`,
`thumbnail_gif_always`, `thumbnail_gif_disabled`, `thumbnail_gif_none`, `thumbnail_jpeg_absent`,
`thumbnail_jpeg_always`, `thumbnail_jpeg_disabled`, `thumbnail_jpeg_embedded_absent`,
`thumbnail_jpeg_embedded_absent_max_10`, `thumbnail_jpeg_embedded_absent_max_30`,
`thumbnail_jpeg_embedded_always`, `thumbnail_jpeg_embedded_always_max_10`,
`thumbnail_jpeg_embedded_always_max_30`, `thumbnail_jpeg_embedded_disabled`,
`thumbnail_jpeg_embedded_disabled_max_10`, `thumbnail_jpeg_embedded_disabled_max_30`,
`thumbnail_jpeg_embedded_none`, `thumbnail_jpeg_embedded_none_max_10`,
`thumbnail_jpeg_embedded_none_max_30`, `thumbnail_jpeg_exif_absent`,
`thumbnail_jpeg_exif_absent_max_240`, `thumbnail_jpeg_exif_absent_max_80`,
`thumbnail_jpeg_exif_always`, `thumbnail_jpeg_exif_always_max_240`,
`thumbnail_jpeg_exif_always_max_80`, `thumbnail_jpeg_exif_disabled`,
`thumbnail_jpeg_exif_disabled_max_240`, `thumbnail_jpeg_exif_disabled_max_80`,
`thumbnail_jpeg_exif_none`, `thumbnail_jpeg_exif_none_max_240`, `thumbnail_jpeg_exif_none_max_80`,
`thumbnail_jpeg_exif_without_primary_scan`, `thumbnail_jpeg_none`, `thumbnail_limit_0`,
`thumbnail_limit_1`, `thumbnail_limit_12_5`, `thumbnail_limit_15`, `thumbnail_limit_24`,
`thumbnail_limit_48`, `thumbnail_limit_64`, `thumbnail_limit_7`, `thumbnail_limit_aspect_2_96_1`,
`thumbnail_limit_aspect_2_96_24`, `thumbnail_limit_aspect_2_96_8`, `thumbnail_limit_aspect_96_2_1`,
`thumbnail_limit_aspect_96_2_24`, `thumbnail_limit_aspect_96_2_8`, `thumbnail_limit_infinity`,
`thumbnail_limit_minus1`, `thumbnail_limit_nan`, `thumbnail_limit_negative_infinity`,
`thumbnail_limit_string`, `thumbnail_orientation_1_false`, `thumbnail_orientation_1_true`,
`thumbnail_orientation_2_false`, `thumbnail_orientation_2_omitted`, `thumbnail_orientation_2_true`,
`thumbnail_orientation_3_false`, `thumbnail_orientation_3_omitted`, `thumbnail_orientation_3_true`,
`thumbnail_orientation_4_false`, `thumbnail_orientation_4_omitted`, `thumbnail_orientation_4_true`,
`thumbnail_orientation_5_false`, `thumbnail_orientation_5_omitted`, `thumbnail_orientation_5_true`,
`thumbnail_orientation_6_false`, `thumbnail_orientation_6_omitted`, `thumbnail_orientation_6_true`,
`thumbnail_orientation_7_false`, `thumbnail_orientation_7_omitted`, `thumbnail_orientation_7_true`,
`thumbnail_orientation_8_false`, `thumbnail_orientation_8_omitted`, `thumbnail_orientation_8_true`,
`thumbnail_png_absent`, `thumbnail_png_always`, `thumbnail_png_disabled`, `thumbnail_png_none`,
`thumbnail_png_phys_70_false`, `thumbnail_png_phys_70_true`, `thumbnail_png_phys_71_false`,
`thumbnail_png_phys_71_true`, `thumbnail_webp_absent`, `thumbnail_webp_always`,
`thumbnail_webp_disabled`, `thumbnail_webp_none`.

## Further specification scope

`IO` is https://developer.apple.com/documentation/imageio. None of the names below has an
`api-docs` entry yet.

- 2026-12-18 (spec) Pages with a declaration and no text say nothing of the behavior:
  `CGImageSourceRemoveCacheAtIndex(_:_:)` (IO/cgimagesourceremovecacheatindex(_:_:)),
  `CGImageSourceCopyMetadataAtIndex(_:_:_:)` (IO/cgimagesourcecopymetadataatindex(_:_:_:)), which needs
  `CGImageMetadata`, `kCGImageSourceDecodeRequest` (IO/kcgimagesourcedecoderequest) with the other
  `kCGImageSourceDecode...` constants, `kCGImageSourceGenerateImageSpecificLumaScaling`
  (IO/kcgimagesourcegenerateimagespecificlumascaling) and `kCGImagePropertyPNGSource`
  (IO/kcgimagepropertypngsource). A target app that uses one is the reason to add it.
- 2026-12-18 (spec) `kCGImageSourceAllowableTypes` (IO/kcgimagesourceallowabletypes) is from iOS 27.0,
  after the pinned runtime, 26.2 (`oracle/ORACLE_ENV.json`). The oracle cannot answer for it.
- 2026-12-18 (spec) `CGImageSourceSetAllowableTypes(_:)` (IO/cgimagesourcesetallowabletypes(_:)) works
  once per process and for the rest of its life, so a probe of it would change the probes that run
  after it in the same process. It needs a host that runs it alone.
- 2026-12-18 (spec) Out of the item's goal, which reads bytes the probe carries:
  `CGImageSourceCreateWithURL(_:_:)`, `CGImageSourceCreateWithDataProvider(_:_:)` and
  `CGImageSourceUpdateDataProvider(_:_:_:)`, the auxiliary data
  (`CGImageSourceCopyAuxiliaryDataInfoAtIndex(_:_:_:)`), the animation functions
  (`CGAnimateImageDataWithBlock(_:_:_:)` and `CGAnimateImageAtURLWithBlock(_:_:_:)`), and the property
  keys of other formats and of cameras. All have pages under IO.
- 2026-12-18 (spec) `CFBoolean`, `kCFBooleanTrue` and `CFNumber`
  (https://developer.apple.com/documentation/corefoundation) have no entries. Option values can be
  written as Swift `Bool` and `Int` in a dictionary cast to `CFDictionary`.

## Decode remainder verdicts (2026-12-22)

The target build passed with zero errors and warnings. The twenty public
probes below were run one at a time and all remain failing with their goldens.
Rows and bytes are zero-based and omit stride padding. The letters refer to
the list under the table. The memo's Not probed section says what the records
show so far.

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
- Review finding open, not verified against the oracle: `Sources/ImageIO/GIFAnimation.swift`:150: Open, not verified against the oracle: CGImageSourceCreateImageAtIndex on a GIF whose first or a later frame rectangle extends beyond the logical screen (image size and samples). The target keeps the screen size and clips the frame.
- Review finding open, not verified against the oracle: `Sources/ImageIO/Properties.swift`:420: UIImage.imageOrientation and CGImageSourceCopyPropertiesAtIndex Orientation for a PNG whose eXIf chunk has a wrong CRC, or that holds two eXIf chunks with different orientations.
- Review finding open, not verified against the oracle: `Sources/ImageIO/Properties.swift`:189: CGImageSourceCopyPropertiesAtIndex on a PNG with many large compressed text chunks, or with one that inflates to more than 8,000,000 bytes.
