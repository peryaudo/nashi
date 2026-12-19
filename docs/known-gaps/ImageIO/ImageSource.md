<!-- SPDX-License-Identifier: Apache-2.0 -->
# ImageIO/ImageSource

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
