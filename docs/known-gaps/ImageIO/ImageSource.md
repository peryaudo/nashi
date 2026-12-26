<!-- SPDX-License-Identifier: Apache-2.0 -->
# ImageIO/ImageSource

The public probes that do not pass on the target, by what they wait for. PNG and JPEG
property dictionaries (memo U50–U56) match their goldens.

## Reflected class names

`class_reflection` records `__C.CGImageSourceRef` and `__C.CFArrayRef`; the target gives
`ImageIO.CGImageSource` and `Swift.Array<Swift.AnyHashable>`.

## Mutable data

Open, not verified against the oracle (review finding): `mutable_data_ownership` replaces the
data of a source made with `CGImageSourceCreateWithData` before the first image is asked for,
and records neither count nor status. The target reads a mutable object again at each use. No
golden decides these, and each needs a new probe:

- an `NSMutableData` changed after `CGImageSourceUpdateData`;
- a change after an image was already made, or one that changes the length (append,
  shorten);
- the source's count and status after any such change.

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

An ICC profile other than sRGB in a WebP (`ICCP` chunk) or a GIF (`ICCRGBG1012`
extension) traps when an image is asked for. The memo's "Not probed" list names the GIF,
WebP, thumbnail and incremental inputs for which no golden decides the target's answer.

## Thumbnail and incremental inputs without a probe

Open, not verified against the oracle: review findings on thumbnails and incremental
sources. No golden decides these inputs, so what is said of the target comes from the
memo's Not probed list and the probe sources. Each needs a new probe.

- `CGImageSourceCreateThumbnailAtIndex` on a translucent PNG, a gray PNG, a 16-bit PNG
  and a WebP with Exif orientation, each with no options and with Always, WithTransform
  and a maximum below the size: layout, color space, provider bytes and drawn samples.
  The target keeps alpha (`premultipliedFirst`) and does not read the WebP orientation.
- Thumbnail option combinations on a PNG and a JPEG: IfAbsent false alone with a
  maximum, Always false alone with a maximum (the target makes the thumbnail for one
  false make option), Always true with a maximum at and above the size (above it the
  target redraws), a maximum of 0.5 (the target takes it as no maximum), and unequal
  DPI without a maximum.
- Incremental sources that are not final, fed a JPEG, a gray PNG, an RGBA PNG and a
  palette PNG, whole and cut inside the image data: the whole dictionary at index 0,
  the image layout and the provider rows.
- `CGImageSourceCreateImageAtIndex` on a progressive JPEG and a baseline JPEG cut at
  several points inside the scans, from a source that is not final and from
  `CGImageSourceCreateWithData`: nil or the layout and whole provider rows. The target
  shows no progressive samples until the first scan is whole, and leaves a partly
  received row of blocks transparent on an incremental source.
- `CGImageSourceUpdateData` with a final update shorter than an earlier one that was
  not final: type, count, both statuses and FileSize.

## Update through a data provider

`CGImageSourceUpdateDataProvider(_:_:_:)` stays undeclared on the target: it is outside the
item `ImageIO/ThumbnailsAndIncremental`. Only `CGImageSourceUpdateData` feeds an
incremental source, and app source that uses the other does not compile. It waits for an
`api-docs` entry and its compile probe (`tools/api-docs-check` asks for both), and for a
behavior probe.

Its behavior is not verified against the oracle. The behavior probe would feed an
incremental PNG and JPEG source a `CGDataProvider(data:)` of half the file with final
false, then of the whole file with final true, and also call it on a source that is not
incremental. After each call it records type, count, both statuses, FileSize and whether
an image comes back.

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

## JPEG reduced beyond rounding

libjpeg-turbo alone decodes a JPEG at full size and converts its colors (ADR-0303). For a
subsample factor of 2 or more, `Sources/ImageIO/Codecs/shim.h` keeps arithmetic of our own:
the inverse transform of the low coefficients (`nashi_jpeg_dct`, `nashi_jpeg_block`,
`nashi_jpeg_basis`) and the conversion of its components (`nashi_jpeg_channel`). It stays
because the public probes below pass by it, and with the library's scaled decoding they differ
by more than the 2 steps of 255 the comparator allows (ADR-0304; `tools/comparator/README.md`,
"Pixels of a JPEG"). All of them pass on the target. The table gives the library's distance,
measured 2026-12-22. Where that transform does not apply (CMYK, factor 8 of gray and 4:4:4,
and samplings it cannot divide), the library's scaled decoding and color conversion are used.

| Probe | Records | Values beyond 2 | Largest difference |
| --- | --- | --- | --- |
| `subsample_jpeg_alternating_even_rows` | `factor_2_rows`, `factor_3_rows` | 432 of 768 each | 14 |
| | `factor_4_rows` | 96 of 192 | 4 |
| `subsample_jpeg_alternating_odd_rows` | `factor_2_rows`, `factor_3_rows` | 432 of 768 each | 14 |
| | `factor_4_rows` | 96 of 192 | 4 |
| `subsample_jpeg_gradient_even_rows` | `factor_2_rows`, `factor_3_rows` | 8 of 768 each | 3 |
| | `factor_4_rows` | 90 of 192 | 4 |
| `subsample_jpeg_gradient_odd_rows` | `factor_2_rows`, `factor_3_rows` | 4 of 768 each | 3 |
| | `factor_4_rows` | 61 of 192 | 5 |
| `subsample_jpeg_impulse_even_rows` | `factor_2_rows`, `factor_3_rows` | 24 of 768 each | 21 |
| | `factor_4_rows` | 12 of 192 | 7 |
| `subsample_jpeg_impulse_odd_rows` | `factor_2_rows`, `factor_3_rows` | 24 of 768 each | 21 |
| | `factor_4_rows` | 12 of 192 | 7 |
| `subsample_jpeg_odd_4` | `image_provider`, `image_drawn` | 4 of 16 each | 8 |
| `subsample_jpeg_odd_8` | `image_provider`, `image_drawn` | 2 of 16 each | 4 |

## Decode remainder verdicts (2026-12-22)

The public probes named below remain failing with their goldens.
Rows and bytes are zero-based and omit stride padding. The letters refer to
the list under the table. The memo's Not probed section says what the records
show so far.

| Probe | Where (first difference) | Oracle records | Target gives | Observation that would settle the rule |
| --- | --- | --- | --- | --- |
| `frame_order_png_over` | `sequential_2_provider`, sample 5, red | 135 | 134 | A |
| `decode_jpeg_cmyk` | `image_drawn`, first sample | (0.733333, 0.27451, 0.282353, 1) | trap in `CGContext.draw(_:in:byTiling:)` | B and C |
| `jpeg_cmyk_conversion_ramps` | `rgb_0` | (1, 0.998662, 0.996269, 1) | trap in `CGColor.converted(to:intent:options:)` | B |
| `jpeg_cmyk_drawn_ramps` | `drawn`, first pixel | (255, 255, 254, 255) | trap in `CGContext.draw(_:in:byTiling:)` | B and C |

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
- `frame_order_png_over` is one sample: over blend of (40,220,100,128) on
  (230,170,35,255) gives red 134.6. The target truncates it to 134 in any request
  order; the oracle records 134 for frame 1 and for frame 2 asked first, and 135
  for frame 2 asked after frames 0 and 1, where frame 2's rectangle leaves the
  sample untouched. No rule found gives both. `apng_partial_over_request_order` and
  `apng_partial_disposal_request_order` pass: their request orders record no
  difference. An access order of partial over frames that changes a sample on
  several color and alpha pairs could settle the rule.
- Four PNG reduction probes differ from the filter of memo U29 by one level at
  most, in the samples counted here. The six older row probes and the quadrant
  probes hold the same filter to the byte, and no weight quantization tried gives
  all of both. Single impulses of several amplitudes at factor 2, at the columns
  and rows of these samples, could settle the weights.

| Probe | Samples off by one at factor 2, 4, 8 | First sample | Oracle records | Target gives |
| --- | --- | --- | --- | --- |
| `subsample_png_divisible_width_rows` | 11, 2, 1 | `factor_2_rows`, row 3, byte 41 | 135 | 134 |
| `subsample_png_divisible_height_rows` | 4, 3, 0 | `factor_2_rows`, row 5, byte 38 | 148 | 149 |
| `subsample_png_translucent_mixed_rows` | 19, 2, 0 | `factor_2_rows`, row 1, byte 16 | 148 | 149 |
| `subsample_png_gray_mixed_rows` | 2, 0, 0 | `factor_2_rows`, row 8, byte 15 | 173 | 174 |

- PNG reduction inputs without a probe: interlaced PNG and factors above 16. The
  target uses the filter of memo U29 for them.
- Review finding open, not verified against the oracle: `Sources/ImageIO/GIFAnimation.swift`:150: Open, not verified against the oracle: CGImageSourceCreateImageAtIndex on a GIF whose first or a later frame rectangle extends beyond the logical screen (image size and samples). The target keeps the screen size and clips the frame.
- Review finding open, not verified against the oracle: `Sources/ImageIO/Properties.swift`:420: UIImage.imageOrientation and CGImageSourceCopyPropertiesAtIndex Orientation for a PNG whose eXIf chunk has a wrong CRC, or that holds two eXIf chunks with different orientations.
- Review finding open, not verified against the oracle: `Sources/ImageIO/Properties.swift`:189: CGImageSourceCopyPropertiesAtIndex on a PNG with many large compressed text chunks, or with one that inflates to more than 8,000,000 bytes.
- Review finding open, not verified against the oracle: `Sources/ImageIO/Incremental.swift`:104: CGImageSourceCreateImageAtIndex on an incremental source that is not final, fed an RGB PNG with a cICP chunk naming Display P3: color space and samples.
- Review finding open, not verified against the oracle: `Sources/ImageIO/ImageIO.swift`:142: CGImageSourceUpdateData: a JPEG source first fed 5 to 23 bytes and then the whole file with final true: type, count, statuses, primary image index and image.
- Review finding open, not verified against the oracle: `Sources/ImageIO/Thumbnail.swift`:46: CGImageSourceCreateThumbnailAtIndex with kCGImageSourceThumbnailMaxPixelSize given as Int32, Int64 or UInt.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/ImageDrawing.swift`:322: CGContext.draw of a CGImage made over a direct data provider whose callbacks supply no bytes.
- Review finding open, not verified against the oracle: `Sources/ImageIO/Thumbnail.swift`:67: CGImageSourceCreateThumbnailAtIndex on a CMYK JPEG with no options and with Always and a maximum below the size.
- Review finding open, not verified against the oracle: `Sources/ImageIO/Incremental.swift`:49: A partial image from CGImageSourceCreateImageAtIndex read after CGImageSourceUpdateData supplies different data of the same length as before.
- Review finding open, not verified against the oracle: `Sources/ImageIO/WebPAnimation.swift`:68: CGImageSourceCopyPropertiesAtIndex on a WebP with an EXIF chunk holding orientation, resolution and Exif tags: which of Orientation, DPIWidth, DPIHeight, {Exif} and {TIFF} are present. The target reports none of them.
- Review finding open, not verified against the oracle: `Sources/ImageIO/Thumbnail.swift`:14: CGImageSourceCreateThumbnailAtIndex on an incremental source that is not final, fed part or all of an RGB PNG or JPEG: nil or the layout and samples, and CGImageSourceGetStatusAtIndex afterwards.
- Review finding open, not verified against the oracle: `Sources/ImageIO/GIFAnimation.swift`:65: CGImageSourceCopyProperties on a GIF whose repeat count is in an ANIMEXTS1.0 application extension: the {GIF} LoopCount. The target reports 1.
- Review finding open, not verified against the oracle: `Sources/ImageIO/Properties.swift`:142: CGImageSourceCopyPropertiesAtIndex of a JPEG whose Exif UserComment is padded with NUL bytes or spaces, or is empty after its character code: the UserComment value, if any.
- Review finding open, not verified against the oracle: `Sources/ImageIO/ImageIO.swift`: source options given as other number types: `kCGImageSourceSubsampleFactor` 2.0 and 2.5, `kCGImageSourceShouldCache` and `kCGImageSourceCreateThumbnailWithTransform` 0 and 1, and `kCGImageSourceThumbnailMaxPixelSize` `true`: the size of the image each call returns. On the target an exact number converts to the requested type.
- Review finding open, not verified against the oracle: `Sources/ImageIO/ImageIO.swift`:352: CGImageSourceCreateImageAtIndex and UIImage(data:) on a Display P3 JPEG written by CGImageDestinationFinalize or UIImage.jpegData: the reopened image's color space name and its equality with the named Display P3 space.
