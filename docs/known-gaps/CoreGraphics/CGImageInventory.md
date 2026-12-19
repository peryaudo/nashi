<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/CGImageInventory

## Linux baseline

`make conform FILTER=CoreGraphics/CGImageInventory` reported
`public 0/53 PASS (53 FAIL)` with zero TRAP. All 53 compile probes failed
at build time because the target lacks the CoreGraphics module. They remain
unskipped and are owed by the later `CoreGraphics/CGImage` implementing item,
with the prerequisites and behavior scope described in [CGImage.md](CGImage.md).

The following probes wait for `CGBitmapInfo` and its public members and
conformances, including the component and byte-order types:

- `compile_CGBitmapInfo_alpha`
- `compile_CGBitmapInfo_byteOrder`
- `compile_CGBitmapInfo_component`
- `compile_CGBitmapInfo_contains`
- `compile_CGBitmapInfo_formIntersection`
- `compile_CGBitmapInfo_formSymmetricDifference`
- `compile_CGBitmapInfo_formUnion`
- `compile_CGBitmapInfo_init_alpha_component_byteOrder`
- `compile_CGBitmapInfo_init_alpha_component_byteOrder_pixelFormat`
- `compile_CGBitmapInfo_init_arrayLiteral`
- `compile_CGBitmapInfo_init_sequence`
- `compile_CGBitmapInfo_insert`
- `compile_CGBitmapInfo_intersection`
- `compile_CGBitmapInfo_isDisjoint`
- `compile_CGBitmapInfo_isEmpty`
- `compile_CGBitmapInfo_isSubset`
- `compile_CGBitmapInfo_isSuperset`
- `compile_CGBitmapInfo_pixelFormat`
- `compile_CGBitmapInfo_remove`
- `compile_CGBitmapInfo_subtract`
- `compile_CGBitmapInfo_subtracting`
- `compile_CGBitmapInfo_symmetricDifference`
- `compile_CGBitmapInfo_union`
- `compile_CGBitmapInfo_update`

The following wait for `CGImageByteOrderInfo` and `CGImageComponentInfo`
and their declarations:

- `compile_CGImageByteOrderInfo_order16Host`
- `compile_CGImageByteOrderInfo_order32Host`
- `compile_CGImageComponentInfo_conforms_BitwiseCopyable`
- `compile_CGImageComponentInfo_conforms_CaseIterable`
- `compile_CGImageComponentInfo_conforms_CustomDebugStringConvertible`
- `compile_CGImageComponentInfo_conforms_Equatable`
- `compile_CGImageComponentInfo_conforms_Hashable`
- `compile_CGImageComponentInfo_conforms_RawRepresentable`
- `compile_CGImageComponentInfo_conforms_Sendable`
- `compile_CGImageComponentInfo_float`
- `compile_CGImageComponentInfo_init_rawValue`
- `compile_CGImageComponentInfo_integer`
- `compile_CGImageComponentInfo_rawValue`
- `compile_type_CGImageComponentInfo`

The following wait for the `CGImage` and `CGDataProvider` declarations;
the `typeID` probes also require `CFTypeID`. Behavior of masking belongs to
`CoreGraphics/ClipMasks` and behavior of file decoding to the `ImageIO` areas.

- `compile_CGDataProvider_typeID`
- `compile_CGImage_calculatedContentAverageLightLevel`
- `compile_CGImage_calculatedContentHeadroom`
- `compile_CGImage_containsImageSpecificToneMappingMetadata`
- `compile_CGImage_contentAverageLightLevel`
- `compile_CGImage_contentHeadroom`
- `compile_CGImage_copyWithCalculatedHDRStats`
- `compile_CGImage_copy_contentAverageLightLevel`
- `compile_CGImage_copy_maskingColorComponents`
- `compile_CGImage_init_headroom`
- `compile_CGImage_init_jpeg`
- `compile_CGImage_init_png`
- `compile_CGImage_masking`
- `compile_CGImage_shouldToneMap`
- `compile_CGImage_typeID`
