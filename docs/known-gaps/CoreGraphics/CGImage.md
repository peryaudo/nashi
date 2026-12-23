<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/CGImage

## Target conformance

`make build` passed. The latest `make conform FILTER=CoreGraphics/CGImage`
reported `CoreGraphics/CGImage: public 363/367 PASS (4 FAIL)`. All ordinary crop probes pass,
including the nonzero-index Data slice readback and crop.
The following probes remain unedited.

Non-finite crop input (allowed by the item goal).

- `crop_nan`

Reflected class names differ from the Objective-C class names. The current CFURL alias is a value
declared in `Sources/CoreGraphics/CFTypes.swift`, and the other three are Swift classes of Nashi.

- `reflected_CFURL`
- `reflected_CGDataProvider`
- `reflected_CGImage`

## Members without specified behavior

Since 2026-12-19 these have `api-docs` entries with compile probes (`docs/spec/CoreGraphics/CGImageInventory.md`).
Those probes cover the declaration only. Their Linux baseline and individual gaps are recorded in
[CGImageInventory.md](CGImageInventory.md).

- 2026-12-18 `CGImage.masking(_:)` and `copy(maskingColorComponents:)`: they belong to `CoreGraphics/ClipMasks`.
- 2026-12-18 `CGImage.init(jpegDataProviderSource:decode:shouldInterpolate:intent:)` and
  `init(pngDataProviderSource:decode:shouldInterpolate:intent:)`: they decode files; not taken up
  while images are made from raw bytes only. The decoders come with the `ImageIO` areas.
- 2026-12-18 High dynamic range: `CGImage.init(headroom:...)`, `contentHeadroom`,
  `calculatedContentHeadroom`, `contentAverageLightLevel`, `calculatedContentAverageLightLevel`,
  `copy(contentAverageLightLevel:)`, `copyWithCalculatedHDRStats()`, `shouldToneMap` and
  `containsImageSpecificToneMappingMetadata`.
- 2026-12-18 `typeID` of `CGImage` and `CGDataProvider`: no module of Nashi declares `CFTypeID`, whose entry is
  in `api-docs/ImageIO.json`.
- 2026-12-18 `CGBitmapInfo.alpha`, `component`, `byteOrder`, `pixelFormat`,
  `init(alpha:component:byteOrder:)` and `init(alpha:component:byteOrder:pixelFormat:)`, the type
  `CGImageComponentInfo`, and `CGImageByteOrderInfo.order16Host` and `order32Host`. Their pages state old
  iOS versions, but they stand in for constants deprecated from iOS 27.3. Whether the pinned Xcode 26.3
  declares them is U1 to U3 of the inventory memo.
- 2026-12-19 The `OptionSet` and `SetAlgebra` members of `CGBitmapInfo`.

## Out-of-scope declarations

Neither has an `api-docs` entry.

- 2026-12-18 `AttachableAsImage` of `CGImage`: a protocol of the Testing framework that needs Xcode 26.4
  (https://developer.apple.com/documentation/testing/attachableasimage), later than the pinned 26.3, so no
  compile probe can be recorded.
- 2026-12-18 The functions of `CFData` and `CFURL`: they belong to the area `CoreFoundation/Basics`.
