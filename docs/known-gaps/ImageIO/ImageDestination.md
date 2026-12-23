<!-- SPDX-License-Identifier: Apache-2.0 -->
# ImageIO/ImageDestination

`IO` is https://developer.apple.com/documentation/imageio. None of the names below has an
`api-docs` entry yet.

- 2026-12-19 (spec) Pages with a declaration and no text say nothing of the behavior:
  `CGImageDestinationAddImageAndMetadata(_:_:_:_:)`
  (IO/cgimagedestinationaddimageandmetadata(_:_:_:_:)) and
  `CGImageDestinationCopyImageSource(_:_:_:_:)`
  (IO/cgimagedestinationcopyimagesource(_:_:_:_:)).
- 2026-12-19 (spec) Keys whose value or effect is `CGImageMetadata`, XMP or GPS data, none of which
  has entries: `kCGImageDestinationMetadata`, `kCGImageDestinationMergeMetadata`,
  `kCGImageMetadataShouldExcludeGPS`, `kCGImageMetadataShouldExcludeXMP`. An area for
  `CGImageMetadata` is the place for them.
- 2026-12-19 (spec) Out of the item's goal, PNG and JPEG:
  `CGImageDestinationAddAuxiliaryDataInfo(_:_:_:)` (depth and matte data) and
  `kCGImageDestinationPreserveGainMap` (gain maps of HEIF).
- 2026-12-19 (spec) `CGImageDestinationCreateWithDataConsumer(_:_:_:_:)` needs `CGDataConsumer`
  (https://developer.apple.com/documentation/coregraphics/cgdataconsumer), a type of CoreGraphics
  without entries. Creation from mutable data and from a URL covers the same output.
- 2026-12-19 (spec) The functions on `CFMutableData`
  (https://developer.apple.com/documentation/corefoundation/cfmutabledata) have no entries. A value
  is made by casting an `NSMutableData`.

## On the Nashi target

`ImageIO/ImageDestination` is in `conformance/TARGET_AREAS.txt`. The writer is
`Sources/ImageIO/ImageDestination.swift`. 388 of the 451 public probes pass. The other 63 are these.

### Orientation given as a floating-point number

`{png,jpeg}_property_orientation_0` to `_9` and their `_dpi` forms (40 probes),
`{png,jpeg}_orientation_conflict{,_dpi}` (4) and `{png,jpeg}_set_{before,after}{,_dpi}` (8).
The probes write `[orientation: 6, quality: 1.0] as CFDictionary`. With Apple's SDK the literal is a
dictionary of `Double`, and the oracle records no `Orientation` (U20). On the target `CFDictionary` is
`[AnyHashable: Any]` (`CoreGraphics`), which types the literal itself: the orientation is an `Int`, and
the target writes and reads back `Orientation`. The writer cannot tell the two apart. The `_int` and
`_double` forms of these probes pass.

### Other differences

| Probe | Oracle | Target | Cause |
|---|---|---|---|
| `jpeg_quality_0_0`, `jpeg_quality_minus1_0` | blue of the fourth sample 0.152941 | 0.137255 | The quantization behind a quality is libjpeg-turbo's; no golden records the oracle's tables. |
| `jpeg_to_jpeg_quality` (0.1) | samples such as 0.356863, 0.305882 | 0.368627, 0.317647 | As above; up to 5/255. |
| `png_layout_p3` | drawn (195,46,111) | (196,47,111) | Drawing converts Display P3 to sRGB one step off (`CoreGraphics`). The written samples agree. |
| `png_physical` | `ProfileName` Calibrated RGB Colorspace, drawn (215,37,78) | no name, (210,35,70) | The source applies no gamma or chromaticities of a PNG (`ImageIO/ImageSource`). |
| `png_layout_mask` | `ProfileName` Generic Gray Gamma 2.2 Profile | none | `png_layout_gray_alpha`, the same layout, has no name; no golden says what the file holds. |
| `{png,jpeg}_mutable_provider_after_add` | the provider follows its `NSMutableData` | a copy | `CFData` is `Data` on the target. |
| `png_layout_cmyk`, `jpeg_layout_cmyk` | drawn (184,114,117) | trap in finalize | Needs the conversion of Apple's CMYK profile. |
| `reflected_names` | `__C.CGImageDestinationRef`, `__C.CFMutableDataRef` | `ImageIO.CGImageDestination`, `Foundation.NSMutableData` | Swift's names of classes whose Objective-C names differ. |

### Traps

`CGImageDestinationAddImageFromSource` traps for a source other than a still PNG or a JPEG, and for
one that says more than the destination writes:
GPS, XMP, compressed PNG text, comments, other Exif, TIFF, IPTC and PNG text entries, and a PNG
calibration other than sRGB's.

Not written, and trapping: GIF, TIFF and the other types of the supported list; images in other color
spaces than sRGB, Display P3, device RGB, the two grays and, for JPEG, generic CMYK, or with
floating-point or packed 5- and 10-bit components; GPS and IPTC dictionaries and Exif, TIFF and PNG
keys that no probe sets.

### Open, not verified against the oracle

Each needs a changed or new probe and an oracle answer. The item's goal admits neither.

- Orientation literals. Writing `6.0` in the 52 probes of "Orientation given as a floating-point
  number" would pass a `Double` on both platforms. Until then, a floating-point
  `kCGImagePropertyOrientation` given with an explicit type is observed only for the value 6, in the
  `_double` probes.
- JPEG quality 0, 0.1, 0.5, 1 and unset: the quantization tables (DQT) and sampling factors of the
  written file, read by a marker parser in the probe. The goldens do not record them.
- PNG from an image mask and from a gray-alpha image: the chunk types and the bodies of `iCCP`,
  `gAMA` and `cHRM`. They would say why only the mask reads back a `ProfileName`.
- PNG written with an Author and a Copyright text: the chunk types and the text chunk keywords. They
  would say what carries the IPTC `Byline` and `CopyrightNotice`.
- Review finding open, not verified against the oracle: `Sources/ImageIO/ImageDestination.swift`:145: CGImageDestinationFinalize of a PNG sequence whose images have the same size but different color spaces (sRGB and Display P3): the colors of the later frames.
- Review finding open, not verified against the oracle: `Sources/ImageIO/ImageDestination.swift`:490: kCGImageDestinationImageMaxPixelSize with very large values (tens of thousands and above) on a small image: whether finalize succeeds and what size is written.
- `CGImageDestinationAddImageFromSource` with each frame of an animated PNG, a GIF and a WebP source
  added to a PNG destination: the finalize result and the container and frame property dictionaries
  of the written file, delays and loop count included. The target traps for these sources.
- `CGImageDestinationAddImageFromSource` from a Display P3 JPEG to JPEG with
  `kCGImageDestinationOptimizeColorForSharing` true: the read-back `ProfileName` and drawn samples.
  The `_sharing_p3_true` probes add a `CGImage`, not a frame of a source.
- Review finding open, not verified against the oracle: `Sources/ImageIO/InheritedMetadata.swift`:54: CGImageDestinationAddImageFromSource with a source that has no TIFF resolution and a properties argument giving XResolution and YResolution in the TIFF dictionary, to PNG and to JPEG: whether the written file states that resolution.
- Review finding open, not verified against the oracle: `Sources/ImageIO/InheritedMetadata.swift`:195: CGImageDestinationAddImageFromSource from a JPEG with non-ICC APP2 segments (a multi-picture MPF index) to JPEG: which of them, and which further images, the written file holds.
- Review finding open, not verified against the oracle: `Sources/ImageIO/ImageDestination.swift`:111: CGImageDestinationSetProperties with kCGImageDestinationBackgroundColor, kCGImageDestinationImageMaxPixelSize, kCGImageDestinationOptimizeColorForSharing or a GPS dictionary, then CGImageDestinationAddImage without them: whether the written file reflects the value.
