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
- 2026-12-19 (spec) The functions on `CFMutableData`
  (https://developer.apple.com/documentation/corefoundation/cfmutabledata) have no entries. A value
  is made by casting an `NSMutableData`.

## On the Nashi target

`ImageIO/ImageDestination` is in `conformance/TARGET_AREAS.txt`. The writer is
`Sources/ImageIO/ImageDestination.swift`. 447 of the 455 public probes pass. The other 8 are these.

### Differences

| Probe | Oracle | Target | Cause |
|---|---|---|---|
| `jpeg_to_jpeg_quality` (0.1) | samples such as 0.819608, 0.305882 | 0.835294, 0.317647 | Not established. The tables and sampling are the oracle's (`Tests/JPEGTablesApp`); the coded data is libjpeg-turbo's, and the input is decoded and coded anew. Up to 5/255. |
| `jpeg_tables_cmyk_and_thumbnail` | no thumbnail for a 320 x 240 pattern | a 160 x 120 thumbnail | No rule found for which images get a thumbnail: `Tests/JPEGTablesApp` records none for most noisy patterns, but one at 161 x 120 and not at 160 x 120. The CMYK and main-image tables agree. |
| `png_layout_p3` | drawn (195,46,111) | (196,47,111) | Drawing converts Display P3 to sRGB one step off (`CoreGraphics`). The written samples agree. |
| `png_physical` | `ProfileName` Calibrated RGB Colorspace, drawn (215,37,78) | no name, (210,35,70) | The source applies no gamma or chromaticities of a PNG (`ImageIO/ImageSource`). |
| `png_layout_mask` | `ProfileName` Generic Gray Gamma 2.2 Profile | none | `png_layout_gray_alpha`, the same layout, has no name; no golden says what the file holds. |
| `png_layout_cmyk`, `jpeg_layout_cmyk` | drawn (184,114,117) | trap in finalize | Needs the conversion of Apple's CMYK profile. |
| `reflected_names` | `__C.CGImageDestinationRef` | `ImageIO.CGImageDestination` | Swift's name of a class whose Objective-C name differs. |

### Core Foundation types

`CFDictionary` is the reference type that `NSDictionary` bridges with (ADR-0306). Two names are not:

- `CFMutableDictionary` is not declared. It needs an `api-docs` entry with a compile probe, a typedef
  marked `objc_bridge_mutable(NSMutableDictionary)` in `CoreGraphics/CFDictionary.h` and, to be of use,
  the functions that change one.
- `CFArray` is Foundation's `NSArray`. A reference type of its own needs the same header form, a
  conversion at each place that returns or takes one (`CoreText`, `ImageIO`, `CGGradient`, whose
  initializer takes any `Sequence`), equality and hashing as `NSArray`'s, and a probe of the
  reflected name `__C.CFArrayRef`.

`CFDictionary` has no `Equatable` or `Hashable` conformance: each needs `api-docs` entries with compile
probes.

Open, not verified against the oracle (review finding): `CFMutableDictionary` and the two conformances
have no `api-docs` entry and no compile probe, so none of the three is declared. The item's probe set is
closed.

### Traps

`CGImageDestinationAddImageFromSource` traps for a source other than a still PNG or a JPEG, and for
one that says more than the destination writes:
GPS, XMP, compressed PNG text, comments, other Exif, TIFF, IPTC and PNG text entries, and a PNG
calibration other than sRGB's.

Not written, and trapping: GIF, TIFF and the other types of the supported list; images in other color
spaces than sRGB, Display P3, device RGB, the two grays and, for JPEG, generic and device CMYK, or with
floating-point or packed 5- and 10-bit components; GPS and IPTC dictionaries and Exif, TIFF and PNG
keys that no probe sets.

### Open, not verified against the oracle

Each needs an oracle answer. The two probes the item's goal counts are used, so each of these needs
a changed or new probe or a recording.

- Review finding open, not verified against the oracle: which images get no embedded thumbnail from
  `CGImageDestinationFinalize` with `kCGImageDestinationEmbedThumbnail`. For images of growing detail
  at 160 x 120 and 640 x 480: whether a thumbnail is embedded, and the byte length of each one that
  is. They would say what drops it.
- JPEG at quality 0.1 from a JPEG source, and at 0 from an image: the marker segments with their
  lengths and the bytes of the scan, and the same of the quality-1 input file. They would say why
  decoded samples differ under the same tables.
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
- Review finding open, not verified against the oracle: `CGImageDestinationSetProperties` with
  `kCGImagePropertyAPNGLoopCount` given as 2.5, NaN and 1e30: the finalize result and the container's
  `LoopCount`. The target ignores a value that is not a whole number in `Int`'s range. A whole
  floating-point value is established by `png_animation_destination_delay`.
- Review finding open, not verified against the oracle: `Sources/ImageIO/ImageDestination.swift`:184: CGImageDestinationAddImage with Boolean options given as the numbers 0 and 1 (kCGImageDestinationEmbedThumbnail, kCGImageDestinationOptimizeColorForSharing, kCGImagePropertyJFIFIsProgressive): whether the written file takes 1 as true.
- Review finding open, not verified against the oracle: `Sources/ImageIO/ImageDestination.swift`:252: CGImageDestinationAddImage with an integer option that a literal types as Double because a floating-point value stands beside it (kCGImagePropertyTIFFResolutionUnit 3 beside TIFF XResolution and YResolution 100.0; kCGImagePropertyPNGInterlaceType 1 or kCGImagePropertyPNGCompressionFilter beside kCGImagePropertyPNGGamma 0.5): whether the written file honors the value. The target ignores a floating-point value for these keys.
- Review finding open, not verified against the oracle: `conformance/probes/ImageIO/ImageDestination/jpeg_tables_cmyk_and_thumbnail.swift`:414: No passing probe checks CGImageDestination's quantization tables for device CMYK JPEG files over the qualities, or the size and tables of the thumbnail embedded with kCGImageDestinationEmbedThumbnail for an image that the oracle gives one; they follow a recorded app only.
