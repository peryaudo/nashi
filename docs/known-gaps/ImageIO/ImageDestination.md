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
