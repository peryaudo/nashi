<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/CGImage

## Linux baseline

`make conform FILTER=CoreGraphics/CGImage` reported `public 0/361 PASS (361 FAIL)`
with zero TRAP. The probes fail at build time because the target build lacks the
CoreGraphics module. All 361 listed below (129 compile and 232 behavior probes) remain
unskipped and are owed by the later CGImage implementation area, after CoreGraphics
and its prerequisite types are available.

- `bitmap_constants`, `callback_defaults`, `cf_roundtrip`, `compile_CFData_conforms_Equatable`
- `compile_CFData_conforms_Hashable`, `compile_CFData_equal`, `compile_CFData_hash`, `compile_CFData_hashValue`
- `compile_CFURL_conforms_Equatable`, `compile_CFURL_conforms_Hashable`, `compile_CFURL_equal`, `compile_CFURL_hash`
- `compile_CFURL_hashValue`, `compile_CGBitmapInfo_alphaInfoMask`, `compile_CGBitmapInfo_byteOrder16Big`, `compile_CGBitmapInfo_byteOrder16Little`
- `compile_CGBitmapInfo_byteOrder32Little`, `compile_CGBitmapInfo_byteOrderDefault`, `compile_CGBitmapInfo_byteOrderMask`, `compile_CGBitmapInfo_floatComponents`
- `compile_CGBitmapInfo_floatInfoMask`, `compile_CGContext_makeImage`, `compile_CGDataProviderDirectCallbacks_conforms_BitwiseCopyable`, `compile_CGDataProviderDirectCallbacks_conforms_Sendable`
- `compile_CGDataProviderDirectCallbacks_getBytePointer`, `compile_CGDataProviderDirectCallbacks_getBytesAtPosition`, `compile_CGDataProviderDirectCallbacks_init`, `compile_CGDataProviderDirectCallbacks_init_members`
- `compile_CGDataProviderDirectCallbacks_releaseBytePointer`, `compile_CGDataProviderDirectCallbacks_releaseInfo`, `compile_CGDataProviderDirectCallbacks_version`, `compile_CGDataProviderSequentialCallbacks_conforms_BitwiseCopyable`
- `compile_CGDataProviderSequentialCallbacks_conforms_Sendable`, `compile_CGDataProviderSequentialCallbacks_getBytes`, `compile_CGDataProviderSequentialCallbacks_init`, `compile_CGDataProviderSequentialCallbacks_init_members`
- `compile_CGDataProviderSequentialCallbacks_releaseInfo`, `compile_CGDataProviderSequentialCallbacks_rewind`, `compile_CGDataProviderSequentialCallbacks_skipForward`, `compile_CGDataProviderSequentialCallbacks_version`
- `compile_CGDataProvider_conforms_Equatable`, `compile_CGDataProvider_conforms_Hashable`, `compile_CGDataProvider_data`, `compile_CGDataProvider_equal`
- `compile_CGDataProvider_hash`, `compile_CGDataProvider_hashValue`, `compile_CGDataProvider_info`, `compile_CGDataProvider_init_data`
- `compile_CGDataProvider_init_dataInfo`, `compile_CGDataProvider_init_direct`, `compile_CGDataProvider_init_filename`, `compile_CGDataProvider_init_sequential`
- `compile_CGDataProvider_init_url`, `compile_CGImageAlphaInfo_alphaOnly`, `compile_CGImageAlphaInfo_first`, `compile_CGImageAlphaInfo_none`
- `compile_CGImageAlphaInfo_noneSkipFirst`, `compile_CGImageByteOrderInfo_conforms_BitwiseCopyable`, `compile_CGImageByteOrderInfo_conforms_CaseIterable`, `compile_CGImageByteOrderInfo_conforms_CustomDebugStringConvertible`
- `compile_CGImageByteOrderInfo_conforms_Equatable`, `compile_CGImageByteOrderInfo_conforms_Hashable`, `compile_CGImageByteOrderInfo_conforms_RawRepresentable`, `compile_CGImageByteOrderInfo_conforms_Sendable`
- `compile_CGImageByteOrderInfo_init_rawValue`, `compile_CGImageByteOrderInfo_order16Big`, `compile_CGImageByteOrderInfo_order16Little`, `compile_CGImageByteOrderInfo_order32Big`
- `compile_CGImageByteOrderInfo_order32Little`, `compile_CGImageByteOrderInfo_orderDefault`, `compile_CGImageByteOrderInfo_orderMask`, `compile_CGImageByteOrderInfo_rawValue`
- `compile_CGImagePixelFormatInfo_RGB101010`, `compile_CGImagePixelFormatInfo_RGB555`, `compile_CGImagePixelFormatInfo_RGB565`, `compile_CGImagePixelFormatInfo_RGBCIF10`
- `compile_CGImagePixelFormatInfo_conforms_BitwiseCopyable`, `compile_CGImagePixelFormatInfo_conforms_CaseIterable`, `compile_CGImagePixelFormatInfo_conforms_CustomDebugStringConvertible`, `compile_CGImagePixelFormatInfo_conforms_Equatable`
- `compile_CGImagePixelFormatInfo_conforms_Hashable`, `compile_CGImagePixelFormatInfo_conforms_RawRepresentable`, `compile_CGImagePixelFormatInfo_conforms_Sendable`, `compile_CGImagePixelFormatInfo_init_rawValue`
- `compile_CGImagePixelFormatInfo_mask`, `compile_CGImagePixelFormatInfo_packed`, `compile_CGImagePixelFormatInfo_rawValue`, `compile_CGImage_alphaInfo`
- `compile_CGImage_bitmapInfo`, `compile_CGImage_bitsPerComponent`, `compile_CGImage_bitsPerPixel`, `compile_CGImage_byteOrderInfo`
- `compile_CGImage_bytesPerRow`, `compile_CGImage_colorSpace`, `compile_CGImage_conforms_Equatable`, `compile_CGImage_conforms_Hashable`
- `compile_CGImage_conforms_Sendable`, `compile_CGImage_copy`, `compile_CGImage_copy_colorSpace`, `compile_CGImage_cropping`
- `compile_CGImage_dataProvider`, `compile_CGImage_decode`, `compile_CGImage_equal`, `compile_CGImage_hash`
- `compile_CGImage_hashValue`, `compile_CGImage_height`, `compile_CGImage_init_mask`, `compile_CGImage_init_provider`
- `compile_CGImage_isMask`, `compile_CGImage_pixelFormatInfo`, `compile_CGImage_renderingIntent`, `compile_CGImage_shouldInterpolate`
- `compile_CGImage_utType`, `compile_CGImage_width`, `compile_kCGBitmapByteOrder16Host`, `compile_kCGBitmapByteOrder32Host`
- `compile_type_CFData`, `compile_type_CFURL`, `compile_type_CGDataProvider`, `compile_type_CGDataProviderDirectCallbacks`
- `compile_type_CGDataProviderGetBytePointerCallback`, `compile_type_CGDataProviderGetBytesAtPositionCallback`, `compile_type_CGDataProviderGetBytesCallback`, `compile_type_CGDataProviderReleaseBytePointerCallback`
- `compile_type_CGDataProviderReleaseDataCallback`, `compile_type_CGDataProviderReleaseInfoCallback`, `compile_type_CGDataProviderRewindCallback`, `compile_type_CGDataProviderSequentialCallbacks`
- `compile_type_CGDataProviderSkipForwardCallback`, `compile_type_CGImage`, `compile_type_CGImageByteOrderInfo`, `compile_type_CGImagePixelFormatInfo`
- `copy_alpha`, `copy_alpha_snapshot`, `copy_gray`, `copy_image`
- `copy_mask`, `copy_mask_space`, `copy_mismatch`, `copy_srgb`
- `create_alpha_rgb`, `create_below_last_row`, `create_bit_row_below_minimum`, `create_bit_row_minimum`
- `create_empty`, `create_extra_bytes`, `create_five_component`, `create_invalid_alpha`
- `create_last_padding`, `create_negative_height`, `create_negative_width`, `create_odd_stride`
- `create_short_byte`, `create_short_pixel`, `create_short_row`, `create_short_stride`
- `create_wrong_space`, `create_zero_component`, `create_zero_height`, `create_zero_stride`
- `create_zero_width`, `crop_bit`, `crop_bottom`, `crop_fractional`
- `crop_bit_aligned`, `crop_bit_aligned_offset`, `crop_bit_left_edge`, `crop_bit_offset_row`
- `crop_bit_perturb_5_8`, `crop_bit_perturb_9_8`, `crop_bit_perturb_24_8`, `crop_bit_perturb_5_10`, `crop_bit_perturb_24_10`
- `crop_bit_perturb_24_8_w5_h4`, `crop_bit_perturb_24_8_w5_h5`
- `crop_bit_one_row`, `crop_bit_three_rows`, `crop_bit_tall`, `crop_bit_tall_distinct_pattern`
- `crop_bit_tall_other_origin`, `crop_bit_tall_two_rows`, `crop_bit_tall_wide_crop`, `crop_bit_tall_wide_stride`
- `crop_four_bit_aligned`, `crop_four_bit_aligned_offset`, `crop_four_bit_left_edge`, `crop_four_bit_offset_row`
- `crop_four_bit_perturb_5_8`, `crop_four_bit_perturb_9_8`, `crop_four_bit_perturb_24_8`, `crop_four_bit_perturb_5_10`, `crop_four_bit_perturb_24_10`
- `crop_four_bit_perturb_24_8_w5_h4`, `crop_four_bit_perturb_24_8_w5_h5`, `crop_four_bit_perturb_24_7_w5_h3`, `crop_four_bit_perturb_24_7_w7_h3`
- `crop_four_bit_perturb_24_9_w5_h3`, `crop_four_bit_perturb_24_9_w7_h3`, `crop_four_bit_perturb_24_10_w7_h3`
- `crop_four_bit_perturb_24_8_w5_h6`, `crop_four_bit_perturb_24_9_w5_h6`, `crop_four_bit_perturb_24_10_w5_h6`
- `crop_four_bit_one_row`, `crop_four_bit_three_rows`, `crop_four_bit_tall`, `crop_four_bit_tall_distinct_pattern`
- `crop_four_bit_tall_other_origin`, `crop_four_bit_tall_two_rows`, `crop_four_bit_tall_wide_crop`, `crop_four_bit_tall_wide_stride`
- `crop_infinite`, `crop_inside`, `crop_left`, `crop_mask`
- `crop_mask_aligned`, `crop_mask_aligned_offset`, `crop_mask_left_edge`, `crop_mask_offset_row`
- `crop_mask_perturb_5_8`, `crop_mask_perturb_9_8`, `crop_mask_perturb_24_8`, `crop_mask_perturb_5_10`, `crop_mask_perturb_24_10`
- `crop_mask_perturb_24_8_w5_h4`, `crop_mask_perturb_24_8_w5_h5`
- `crop_mask_perturb_24_8_w5_h6`, `crop_mask_perturb_24_9_w5_h6`, `crop_mask_perturb_24_10_w5_h6`
- `crop_mask_one_row`, `crop_mask_three_rows`, `crop_mask_tall`, `crop_mask_tall_distinct_pattern`
- `crop_mask_tall_other_origin`, `crop_mask_tall_two_rows`, `crop_mask_tall_wide_crop`, `crop_mask_tall_wide_stride`
- `crop_nan`, `crop_negative`, `crop_nested`, `crop_null`
- `crop_outside`, `crop_right`, `crop_top`, `crop_touch`
- `crop_zero`, `crop_zero_fraction`, `crop_zero_width`, `decode_different`
- `decode_gray`, `decode_identity`, `decode_mask`, `decode_nil`
- `direct_both`, `direct_image`, `direct_negative`, `direct_neither`
- `direct_nil_info`, `direct_nil_pointer`, `direct_pointer`, `direct_position`
- `direct_short`, `direct_version`, `format_alpha_gray`, `format_argb`
- `format_bgra`, `format_gamma_gray`, `format_gray1`, `format_gray16`
- `format_gray2`, `format_gray4`, `format_gray8`, `format_gray_alpha`
- `format_gray_straight`, `format_packed555`, `format_packed565_five`, `format_packed565_six`
- `format_rgb101010_noneSkipFirst`, `format_rgb101010_noneSkipLast`, `format_rgb24`, `format_rgb555`
- `format_rgba`, `format_rgba16`, `format_rgba_big`, `format_rgba_float`
- `format_rgba_half`, `format_rgbcif10_noneSkipFirst`, `format_rgbcif10_noneSkipLast`, `format_skip_first`
- `format_skip_last`, `format_srgb`, `format_straight_argb`, `format_straight_rgba`
- `image_equality`, `intent_absoluteColorimetric`, `intent_defaultIntent`, `intent_perceptual`
- `intent_relativeColorimetric`, `intent_saturation`, `mask_16_16`, `mask_1_1`
- `mask_2_2`, `mask_3_3`, `mask_4_4`, `mask_4_8`
- `mask_8_8`, `memory_image_false`, `memory_image_true`, `memory_nil_info`
- `provider_bytes`, `provider_empty`, `provider_equality`, `provider_filename_absent`
- `provider_filename_file`, `provider_filename_folder`, `provider_filename_remove`, `provider_filename_rewrite`
- `provider_memory_0_false`, `provider_memory_0_true`, `provider_memory_8_false`, `provider_memory_8_true`
- `provider_memory_8_unread`
- `provider_mutable_false`, `provider_mutable_true`, `provider_single`, `provider_url_absent`
- `provider_url_file`, `provider_url_folder`, `provider_url_remove`, `provider_url_rewrite`
- `reflected_CFData`, `reflected_CFURL`, `reflected_CGDataProvider`, `reflected_CGDataProviderDirectCallbacks`
- `reflected_CGDataProviderSequentialCallbacks`, `reflected_CGImage`, `reflected_CGImageByteOrderInfo`, `reflected_CGImagePixelFormatInfo`
- `sequential_image`, `sequential_missing`, `sequential_missing_rewind`, `sequential_missing_skip`
- `sequential_nil_info`, `sequential_reads`, `snapshot_bgra_0`, `snapshot_bgra_16`
- `snapshot_caller_read`, `snapshot_caller_unread`, `snapshot_equality`, `snapshot_fill_read`
- `snapshot_fill_unread`, `snapshot_gray_0`, `snapshot_gray_8`, `snapshot_memory_read`
- `snapshot_memory_unread`, `snapshot_rgba_0`, `snapshot_rgba_16`, `snapshot_skip_0`
- `snapshot_skip_16`, `values_CGImageAlphaInfo`, `values_CGImageByteOrderInfo`, `values_CGImagePixelFormatInfo`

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
