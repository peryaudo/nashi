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
`Sources/ImageIO/ImageDestination.swift`. 60 of the 451 public probes pass. The other 391 are these.

`reflected_names` records Swift's names of classes whose Objective-C names differ: the oracle gives
`__C.CGImageDestinationRef` and `__C.CFMutableDataRef`, the target `ImageIO.CGImageDestination` and
`Foundation.NSMutableData`.

The 390 probes listed at the end import `CFGetTypeID` and `CFBooleanGetTypeID` from the module
`CoreFoundation`, which the target lacks, and do not build. So the oracle judges nothing on the target
of what they read back: properties, several images, finalizing and the failures. How the target gets
the module is the queued item `CoreFoundation/TypesTrial` (BACKLOG.md), to which
`ImageIO/DecodeRemainder` leaves the source's probes of this kind too. Those that read properties back
also wait for `CGImageSourceCopyProperties` and `CGImageSourceCopyPropertiesAtIndex`, which are
unimplemented for what they read (area `ImageIO/ImageSource`).

Scratch copies of the pixel probes, without that import and the property reading, gave on the target
these differences from the oracle's drawn samples (the second, third or fourth of the four):

| Probe | Oracle | Target |
|---|---|---|
| `jpeg_quality_0_0`, `jpeg_quality_minus1_0` | (26,78,223), (234,170,39) | (27,79,224), (232,168,35) |
| `jpeg_to_jpeg_quality` (quality 0.1) | (26,78,223), (234,170,39) | (26,82,221), (231,172,34) |
| `png_physical` | (215,37,78,255) first | (210,35,70,255) first |

The first two exceed the tolerance of 2/255: the quantization behind a quality is libjpeg-turbo's, and
no golden records the oracle's tables. `png_physical` differs because the source does not apply a PNG's
gamma and chromaticities. The `sameProviderPixels` records of all 36 `*_to_*` probes that write an
image agreed, as did the other samples and the PNG provider bytes and layouts looked at.

What the code shows will still differ once those probes build:

- `*_mutable_provider_after_add`: the oracle's provider changes with its `NSMutableData`; on the
  target `CFData` is `Data`, so the provider holds a copy.
- `*_sharing_p3_*`, `*_layout_p3`: `CGColorSpace.displayP3` is not declared (`CoreGraphics/ColorSpaces`).
- `*_layout_cmyk`: `CGColorSpaceCreateDeviceCMYK` is not declared. A PNG of a CMYK image also needs a
  conversion to sRGB, which traps: the oracle records (184,114,117).

`CGImageDestinationAddImageFromSource` traps for a source that says more than the destination writes:
GPS, XMP, compressed PNG text, comments, other Exif, TIFF, IPTC and PNG text entries, and calibration
without an sRGB chunk.

Not written, and trapping: GIF, TIFF and the other types of the supported list; images in other color
spaces than sRGB, device RGB, the two grays and, for JPEG, generic CMYK, or with floating-point or
packed 5- and 10-bit components; GPS and IPTC dictionaries and Exif, TIFF and PNG keys that no probe
sets.

### Probes that wait for CoreFoundation

The import serves the recording helper's test for Booleans, and a test of the `NSNumber`'s `objCType`
against `c` could take its place; `identity` also compares `CFGetTypeID` of a destination with
`CGImageDestinationGetTypeID()`, which has no such substitute. The item that brought the area to the
target adds and changes no probe, so the rewrite is left to a probe item, which needs a fresh oracle
answer for every rewritten probe. Those that read properties back would still fail afterwards, until
`ImageIO/ImageSource` reads them.

`identity`, `jpeg_after_final_add`, `jpeg_after_final_add_readback`, `jpeg_after_final_set`,
`jpeg_after_final_set_readback`, `jpeg_alpha_alpha`, `jpeg_alpha_default`, `jpeg_alpha_gray`,
`jpeg_alpha_rgb`, `jpeg_context_mutation`, `jpeg_date_exif`, `jpeg_date_invalid`, `jpeg_date_iso_local`,
`jpeg_date_iso_zone`, `jpeg_default`, `jpeg_dpi_144_144`, `jpeg_dpi_144_None`, `jpeg_dpi_300_150`,
`jpeg_dpi_72_72`, `jpeg_excess`, `jpeg_finalize_twice`, `jpeg_finalize_twice_readback`, `jpeg_flat_black`,
`jpeg_flat_blue`, `jpeg_flat_green`, `jpeg_flat_red`, `jpeg_flat_white`,
`jpeg_invalid_numeric_png_dictionary`, `jpeg_invalid_string_dpi`, `jpeg_invalid_unknown_property`,
`jpeg_jfif_false`, `jpeg_jfif_true`, `jpeg_layout_cmyk`, `jpeg_layout_gray`, `jpeg_layout_gray_alpha`,
`jpeg_layout_mask`, `jpeg_layout_p3`, `jpeg_layout_premul_first_little`, `jpeg_layout_premul_last`,
`jpeg_layout_rgb16`, `jpeg_layout_skip_last`, `jpeg_layout_straight_last_half_alpha`, `jpeg_max_0`,
`jpeg_max_1`, `jpeg_max_100`, `jpeg_max_24`, `jpeg_max_48`, `jpeg_max_7`, `jpeg_max_minus1`,
`jpeg_max_portrait`, `jpeg_missing`, `jpeg_mutable_provider_after_add`, `jpeg_no_image`, `jpeg_nonempty`,
`jpeg_option_empty`, `jpeg_option_orientation_0`, `jpeg_option_orientation_0_dpi`,
`jpeg_option_orientation_0_dpi_int`, `jpeg_option_orientation_1`, `jpeg_option_orientation_1_dpi`,
`jpeg_option_orientation_1_dpi_int`, `jpeg_option_orientation_2`, `jpeg_option_orientation_2_dpi`,
`jpeg_option_orientation_2_dpi_int`, `jpeg_option_orientation_3`, `jpeg_option_orientation_3_dpi`,
`jpeg_option_orientation_3_dpi_int`, `jpeg_option_orientation_4`, `jpeg_option_orientation_4_dpi`,
`jpeg_option_orientation_4_dpi_int`, `jpeg_option_orientation_5`, `jpeg_option_orientation_5_dpi`,
`jpeg_option_orientation_5_dpi_int`, `jpeg_option_orientation_6`, `jpeg_option_orientation_6_dpi`,
`jpeg_option_orientation_6_dpi_double`, `jpeg_option_orientation_6_dpi_double_png_metadata`,
`jpeg_option_orientation_6_dpi_int`, `jpeg_option_orientation_6_dpi_int_png_metadata`,
`jpeg_option_orientation_6_int`, `jpeg_option_orientation_7`, `jpeg_option_orientation_7_dpi`,
`jpeg_option_orientation_7_dpi_int`, `jpeg_option_orientation_8`, `jpeg_option_orientation_8_dpi`,
`jpeg_option_orientation_8_dpi_int`, `jpeg_option_orientation_9`, `jpeg_option_orientation_9_dpi`,
`jpeg_option_orientation_9_dpi_int`, `jpeg_option_unknown`, `jpeg_orientation_conflict`,
`jpeg_orientation_conflict_dpi`, `jpeg_orientation_conflict_dpi_int`, `jpeg_property_orientation_0`,
`jpeg_property_orientation_0_dpi`, `jpeg_property_orientation_0_dpi_int`, `jpeg_property_orientation_1`,
`jpeg_property_orientation_1_dpi`, `jpeg_property_orientation_1_dpi_int`, `jpeg_property_orientation_2`,
`jpeg_property_orientation_2_dpi`, `jpeg_property_orientation_2_dpi_int`, `jpeg_property_orientation_3`,
`jpeg_property_orientation_3_dpi`, `jpeg_property_orientation_3_dpi_int`, `jpeg_property_orientation_4`,
`jpeg_property_orientation_4_dpi`, `jpeg_property_orientation_4_dpi_int`, `jpeg_property_orientation_5`,
`jpeg_property_orientation_5_dpi`, `jpeg_property_orientation_5_dpi_int`, `jpeg_property_orientation_6`,
`jpeg_property_orientation_6_dpi`, `jpeg_property_orientation_6_dpi_double`,
`jpeg_property_orientation_6_dpi_double_png_metadata`, `jpeg_property_orientation_6_dpi_int`,
`jpeg_property_orientation_6_dpi_int_png_metadata`, `jpeg_property_orientation_6_int`,
`jpeg_property_orientation_7`, `jpeg_property_orientation_7_dpi`, `jpeg_property_orientation_7_dpi_int`,
`jpeg_property_orientation_8`, `jpeg_property_orientation_8_dpi`, `jpeg_property_orientation_8_dpi_int`,
`jpeg_property_orientation_9`, `jpeg_property_orientation_9_dpi`, `jpeg_property_orientation_9_dpi_int`,
`jpeg_quality_0_0`, `jpeg_quality_0_5`, `jpeg_quality_1_0`, `jpeg_quality_2_0`, `jpeg_quality_comparison`,
`jpeg_quality_minus1_0`, `jpeg_sequence_2`, `jpeg_sequence_3`, `jpeg_set_after`, `jpeg_set_after_dpi`,
`jpeg_set_before`, `jpeg_set_before_dpi`, `jpeg_set_nil`, `jpeg_set_nil_dpi`,
`jpeg_set_quality_conflict_after`, `jpeg_set_quality_conflict_before`, `jpeg_set_twice`, `jpeg_set_twice_dpi`,
`jpeg_sharing_p3_false`, `jpeg_sharing_p3_true`, `jpeg_sharing_srgb_false`, `jpeg_sharing_srgb_true`,
`jpeg_size_17_9`, `jpeg_size_1_1`, `jpeg_thumbnail_absent`, `jpeg_thumbnail_false`, `jpeg_thumbnail_true`,
`jpeg_tiff_exif`, `jpeg_tiff_orientation_without_dpi`, `jpeg_to_jpeg_nested_remove`,
`jpeg_to_jpeg_nested_resolution_override`, `jpeg_to_jpeg_nested_resolution_remove`, `jpeg_to_jpeg_nil`,
`jpeg_to_jpeg_override`, `jpeg_to_jpeg_quality`, `jpeg_to_jpeg_remove`, `jpeg_to_jpeg_resolution_override`,
`jpeg_to_jpeg_resolution_remove`, `jpeg_to_png_nested_remove`, `jpeg_to_png_nested_resolution_override`,
`jpeg_to_png_nested_resolution_remove`, `jpeg_to_png_nil`, `jpeg_to_png_override`, `jpeg_to_png_remove`,
`jpeg_to_png_resolution_override`, `jpeg_to_png_resolution_remove`, `jpeg_url_existing`,
`jpeg_url_missing_parent`, `jpeg_url_new`, `jpeg_url_nonfile`, `jpeg_wrong_dimensions`,
`jpeg_wrong_properties`, `jpeg_zero_no_image`, `jpeg_zero_one_image`, `png_after_final_add`,
`png_after_final_add_readback`, `png_after_final_set`, `png_after_final_set_readback`, `png_alpha_alpha`,
`png_alpha_default`, `png_alpha_gray`, `png_alpha_rgb`, `png_animation_destination_delay`,
`png_animation_frame_loop`, `png_animation_loop_0`, `png_animation_loop_1`, `png_animation_loop_3`,
`png_animation_unclamped`, `png_context_mutation`, `png_date_exif`, `png_date_invalid`, `png_date_iso_local`,
`png_date_iso_zone`, `png_default`, `png_dpi_144_144`, `png_dpi_144_None`, `png_dpi_300_150`, `png_dpi_72_72`,
`png_excess`, `png_filter_0_nested`, `png_filter_0_top`, `png_filter_filter_avg_nested`,
`png_filter_filter_avg_top`, `png_filter_filter_none_nested`, `png_filter_filter_none_top`,
`png_filter_filter_paeth_nested`, `png_filter_filter_paeth_top`, `png_filter_filter_sub_filter_up_nested`,
`png_filter_filter_sub_filter_up_top`, `png_filter_filter_sub_nested`, `png_filter_filter_sub_top`,
`png_filter_filter_up_nested`, `png_filter_filter_up_top`, `png_filter_no_filters_nested`,
`png_filter_no_filters_top`, `png_finalize_twice`, `png_finalize_twice_readback`,
`png_invalid_numeric_png_dictionary`, `png_invalid_string_dpi`, `png_invalid_unknown_property`,
`png_layout_cmyk`, `png_layout_gray`, `png_layout_gray_alpha`, `png_layout_mask`, `png_layout_p3`,
`png_layout_premul_first_little`, `png_layout_premul_last`, `png_layout_rgb16`, `png_layout_skip_last`,
`png_layout_straight_last_half_alpha`, `png_max_0`, `png_max_1`, `png_max_100`, `png_max_24`, `png_max_48`,
`png_max_7`, `png_max_minus1`, `png_max_portrait`, `png_missing`, `png_mutable_provider_after_add`,
`png_no_image`, `png_nonempty`, `png_option_empty`, `png_option_orientation_0`,
`png_option_orientation_0_dpi`, `png_option_orientation_0_dpi_int`, `png_option_orientation_1`,
`png_option_orientation_1_dpi`, `png_option_orientation_1_dpi_int`, `png_option_orientation_2`,
`png_option_orientation_2_dpi`, `png_option_orientation_2_dpi_int`, `png_option_orientation_3`,
`png_option_orientation_3_dpi`, `png_option_orientation_3_dpi_int`, `png_option_orientation_4`,
`png_option_orientation_4_dpi`, `png_option_orientation_4_dpi_int`, `png_option_orientation_5`,
`png_option_orientation_5_dpi`, `png_option_orientation_5_dpi_int`, `png_option_orientation_6`,
`png_option_orientation_6_dpi`, `png_option_orientation_6_dpi_double`,
`png_option_orientation_6_dpi_double_png_metadata`, `png_option_orientation_6_dpi_int`,
`png_option_orientation_6_dpi_int_png_metadata`, `png_option_orientation_6_int`, `png_option_orientation_7`,
`png_option_orientation_7_dpi`, `png_option_orientation_7_dpi_int`, `png_option_orientation_8`,
`png_option_orientation_8_dpi`, `png_option_orientation_8_dpi_int`, `png_option_orientation_9`,
`png_option_orientation_9_dpi`, `png_option_orientation_9_dpi_int`, `png_option_unknown`,
`png_orientation_conflict`, `png_orientation_conflict_dpi`, `png_orientation_conflict_dpi_int`,
`png_physical`, `png_property_orientation_0`, `png_property_orientation_0_dpi`,
`png_property_orientation_0_dpi_int`, `png_property_orientation_1`, `png_property_orientation_1_dpi`,
`png_property_orientation_1_dpi_int`, `png_property_orientation_2`, `png_property_orientation_2_dpi`,
`png_property_orientation_2_dpi_int`, `png_property_orientation_3`, `png_property_orientation_3_dpi`,
`png_property_orientation_3_dpi_int`, `png_property_orientation_4`, `png_property_orientation_4_dpi`,
`png_property_orientation_4_dpi_int`, `png_property_orientation_5`, `png_property_orientation_5_dpi`,
`png_property_orientation_5_dpi_int`, `png_property_orientation_6`, `png_property_orientation_6_dpi`,
`png_property_orientation_6_dpi_double`, `png_property_orientation_6_dpi_double_png_metadata`,
`png_property_orientation_6_dpi_int`, `png_property_orientation_6_dpi_int_png_metadata`,
`png_property_orientation_6_int`, `png_property_orientation_7`, `png_property_orientation_7_dpi`,
`png_property_orientation_7_dpi_int`, `png_property_orientation_8`, `png_property_orientation_8_dpi`,
`png_property_orientation_8_dpi_int`, `png_property_orientation_9`, `png_property_orientation_9_dpi`,
`png_property_orientation_9_dpi_int`, `png_quality_0_0`, `png_quality_0_5`, `png_quality_1_0`,
`png_quality_2_0`, `png_quality_minus1_0`, `png_sequence_2`, `png_sequence_3`, `png_sequence_destination_dpi`,
`png_sequence_second_24`, `png_sequence_second_64`, `png_set_after`, `png_set_after_dpi`,
`png_set_animation_loop_after_images`, `png_set_animation_loop_before_images`,
`png_set_animation_loop_then_different_key`, `png_set_animation_loop_then_empty`,
`png_set_animation_loop_then_nil`, `png_set_before`, `png_set_before_dpi`, `png_set_nil`, `png_set_nil_dpi`,
`png_set_twice`, `png_set_twice_animation_delay_then_loop`,
`png_set_twice_animation_loop_and_delay_then_loop`, `png_set_twice_animation_loop_then_delay`,
`png_set_twice_dpi`, `png_sharing_p3_false`, `png_sharing_p3_true`, `png_sharing_srgb_false`,
`png_sharing_srgb_true`, `png_size_17_9`, `png_size_1_1`, `png_text_ascii`, `png_text_distinct_values`,
`png_text_unicode`, `png_thumbnail_false`, `png_thumbnail_true`, `png_tiff_exif`,
`png_tiff_orientation_without_dpi`, `png_to_jpeg_minus`, `png_to_jpeg_nested_remove`,
`png_to_jpeg_nested_resolution_override`, `png_to_jpeg_nested_resolution_remove`, `png_to_jpeg_nil`,
`png_to_jpeg_override`, `png_to_jpeg_past`, `png_to_jpeg_remove`, `png_to_jpeg_resolution_override`,
`png_to_jpeg_resolution_remove`, `png_to_png_minus`, `png_to_png_nested_remove`,
`png_to_png_nested_resolution_override`, `png_to_png_nested_resolution_remove`, `png_to_png_nil`,
`png_to_png_override`, `png_to_png_past`, `png_to_png_remove`, `png_to_png_resolution_override`,
`png_to_png_resolution_remove`, `png_url_existing`, `png_url_missing_parent`, `png_url_new`,
`png_url_nonfile`, `png_wrong_dimensions`, `png_wrong_properties`, `png_zero_no_image`, `png_zero_one_image`
