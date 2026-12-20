<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/CGImage

## Target conformance

The first target run reported `CoreGraphics/CGImage: public 322/361 PASS (39 FAIL)`.
The following probes differed in that run. The fixed-layout types and revised crop and sequential
read implementations are pending a repeat run.

- `compile_CGImagePixelFormatInfo_RGB101010`
- `compile_CGImagePixelFormatInfo_RGB555`
- `compile_CGImagePixelFormatInfo_RGB565`
- `compile_CGImagePixelFormatInfo_RGBCIF10`
- `crop_four_bit_offset_row`
- `crop_four_bit_perturb_24_10_w5_h6`
- `crop_four_bit_perturb_24_10_w7_h3`
- `crop_four_bit_perturb_24_7_w5_h3`
- `crop_four_bit_perturb_24_7_w7_h3`
- `crop_four_bit_perturb_24_8`
- `crop_four_bit_perturb_24_8_w5_h4`
- `crop_four_bit_perturb_24_8_w5_h5`
- `crop_four_bit_perturb_24_8_w5_h6`
- `crop_four_bit_perturb_24_9_w5_h6`
- `crop_four_bit_perturb_24_9_w7_h3`
- `crop_four_bit_perturb_5_8`
- `crop_four_bit_perturb_9_8`
- `crop_four_bit_tall`
- `crop_four_bit_tall_distinct_pattern`
- `crop_four_bit_tall_other_origin`
- `crop_four_bit_tall_wide_crop`
- `crop_four_bit_three_rows`
- `crop_mask_perturb_24_10_w5_h6`
- `crop_mask_perturb_24_8_w5_h5`
- `crop_mask_perturb_24_8_w5_h6`
- `crop_mask_perturb_24_9_w5_h6`
- `crop_nan`
- `provider_mutable_false`
- `provider_mutable_true`
- `reflected_CFData`
- `reflected_CFURL`
- `reflected_CGDataProvider`
- `reflected_CGDataProviderDirectCallbacks`
- `reflected_CGDataProviderSequentialCallbacks`
- `reflected_CGImage`
- `reflected_CGImageByteOrderInfo`
- `reflected_CGImagePixelFormatInfo`
- `sequential_nil_info`
- `values_CGImagePixelFormatInfo`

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
- 2026-12-18 The functions of `CFData` and `CFURL`, which are names with their conformances only; they
  belong to a module `CoreFoundation`, which the target lacks.
