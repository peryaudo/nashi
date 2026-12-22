<!-- SPDX-License-Identifier: Apache-2.0 -->
# ImageIO/ImageSource

## GIF and WebP sources

GIF and WebP sources open, count and decode (memo U46–U49). The public
GIF and WebP probes that neither read properties nor import
`CoreFoundation` pass, but for two of incremental loading:

| Probe | Oracle records | Target gives |
| --- | --- | --- |
| `incremental_gif_shorter` | type com.compuserve.gif, count 1, status -1, index status -1 | type nil, count 0, status -4, index status -3 |
| `incremental_webp_shorter` | type org.webmproject.webp, count 1, status -1, index status -1 | type nil, count 0, status -4, index status -3 |

An update that is shorter than the last one and not final replaces the
data on the target; the oracle still answers from the longer data.
`incremental_png_shorter` differs in the same way.

The GIF and WebP probes that import `CoreFoundation` fail to build: the
module of the target lacks `CFDataGetLength`, `CFDataGetBytePtr`,
`CFGetTypeID` and `CFBooleanGetTypeID`. This replaces, for every probe
listed below as needing `CoreFoundation`, the earlier diagnostic that the
module is missing. The `incremental_{gif,webp}_{fresh,growing}` and
`incremental_gif_two_frame_*` probes trap in
`CGImageSourceCopyPropertiesAtIndex`. Property dictionaries and
thumbnails of GIF and WebP remain unimplemented.

Their image records were compared with the goldens through uncommitted
copies of the probes that drop the `CoreFoundation` imports, read the
provider's `Data` directly and leave the property calls out. The image
records (presence, layout, color space, model, provider and drawn samples)
and the `created`, type, count and status records of these 46 probes are
equal to the goldens, with no difference:

- `decode_gif`, `decode_webp`, `decode_webp_lossy`, `decode_webp_translucent`
- `frame_composition_gif_{0,1,2,background,previous}`,
  `frame_composition_webp_{0,background,over,source}`
- `frame_order_gif_{background,previous}`,
  `frame_order_webp_{background,over,source}`
- `later_frame_{gif,webp}`
- `subsample_{gif,webp}_{0,1,2,3,4,8,16,minus2}`
- `{gif,webp}_{extra,header,middle,short,signature}`

Container and frame dictionaries were not compared. The probes themselves
still do not build.

An ICC profile other than sRGB in a WebP (`ICCP` chunk) or a GIF
(`ICCRGBG1012` extension) traps when an image is asked for.

The memo's "Not probed" list names the GIF and WebP inputs for which no
golden decides the target's answer.

## Decode-on-target landing scope

`ImageIO/ImageSource` is in `conformance/TARGET_AREAS.txt`. The ordinary
PNG and JPEG source and decoder implementation is the landing scope.
The public oracle records and the existing target verdicts below retain
the animated PNG, CMYK, subsampling and rounding discrepancies, as well
as GIF, WebP, properties, thumbnail and incremental loading work.

The 288 CoreFoundation-importing probes named below have oracle records
in `conformance/goldens/ImageIO/ImageSource/`. On the target their
compilation requires the missing CoreFoundation module, so no image or
property sample is available to compare for these probes. The original
records remain unchanged.

The decode-on-target full-area rerun exited 2 after 200 build attempts
in 1553 seconds. The judge reported 200 of 685 probes excluded so far,
with the first failing build at `decode_gif.swift:4:13` (`no such module
'CoreFoundation'`). This run produced no final pixel-comparison verdict.
Six separate narrow runs then each reported 1/1 PASS: `decode_png`,
`decode_png_provider`, `decode_jpeg`, `decode_jpeg_provider`, `source_png`
and `source_jpeg`.

After the drawing review restricted `CGContext.draw(_:in:byTiling:)` to
supported color spaces, integer components without decode arrays and
pixel-aligned one-to-one drawing, the build passed. Twenty individual
source and decode runs passed, covering both ordinary source probes,
all ordinary PNG and JPEG drawn probes, and `decode_jpeg_cmyk_provider`.
The unsupported drawing operations are recorded in
`docs/known-gaps/CoreGraphics/ImageDrawing.md`.

Animated PNG container properties remain unimplemented. In U21–U22,
`properties_png_sequence_10` and `sequence_loop_png_three` record FileSize
321 and a `{PNG}` dictionary with canvas 48 × 32, two frame delays 0.05
and 0.11 seconds and LoopCount 3. `CGImageSourceCopyProperties` now traps
for animated PNG rather than returning only FileSize. The
`properties_png_sequence_*` and `sequence_loop_png_*` probes listed below
await the container and frame property dictionaries as well as CoreFoundation.

Embedded ICC color management remains deferred. The PNG decoder detects
an iCCP chunk and the JPEG decoder examines ICC APP2 segments using the
existing codec libraries. RGB profiles recognizable as sRGB from their
matrix and transfer-curve tags retain the sRGB color space; other embedded
profiles cause `CGImageSourceCreateImageAtIndex` to report an unimplemented
diagnostic. This also rejects profiles that require LUT transforms or
cannot be identified. The memo's Not probed entry describes the needed
color-space and drawn-sample observations for other ICC profiles.
Local codec checks with a generated sRGB profile and a modified primary
matrix confirmed acceptance and rejection respectively in both PNG and
JPEG. The target build and separate runs of `decode_png`, `decode_jpeg`,
`decode_png_gray`, `decode_jpeg_gray`, `decode_jpeg_cmyk_provider` and
`apng_separate_default_three` passed after the ICC guard.

For `decode_jpeg_cmyk`, the oracle records a 48 × 32 GenericCMYK image
with 8-bit components and a 192-byte stride. The first drawn sRGB sample
is (0.733333, 0.27451, 0.282353, 1). The target passes the separate
provider probe but traps when drawing the image. `class_reflection` records `__C.CGImageSourceRef`
and `__C.CFArrayRef`, which differ from the target's reflected names.
ImageIO represents the supported type identifiers with a Swift `CFArray`
alias of `[AnyHashable]`, allowing the module to build alongside the Foundation
value types independently of Foundation's Objective-C collection classes.
The build reported zero errors and warnings. The individual target runs of
`supported_identifiers`, `compile_CGImageSourceCopyTypeIdentifiers`,
`decode_png` and `decode_jpeg` each reported 1/1 PASS. The stand-in
Foundation Data fixture now supplies the collection operations APNG needs,
and `ValueTypesTests.testEveryRunBuildsWhatTheSourcesSay` passed.
After restoring the array's Equatable and Hashable conformances, the build
again reported zero errors and warnings. `compile_CFArray_equal`,
`compile_CFArray_hash`, `compile_CFArray_hashValue`,
`compile_conformances_CFArray` and `supported_identifiers` each reported
1/1 PASS.

After correcting short-data recognition and index status, the build
reported zero errors and warnings. `short_hint_png`, `short_hint_jpeg`,
`short_hint_gif`, `short_hint_webp`, `decode_png` and `decode_jpeg` each
reported 1/1 PASS. The signature probes `jpeg_signature`, `gif_signature`,
`png_signature` and `webp_signature` remain in the CoreFoundation import
list below. Their recognition and index-status observations now inform
the implementation as recorded in memo U7 and U39.

The non-finite thumbnail cases `thumbnail_limit_nan`,
`thumbnail_limit_infinity` and `thumbnail_limit_negative_infinity` each
record a 48 × 32 thumbnail on the oracle. The target thumbnail operation
is still unimplemented for valid indices. These cases remain deferred
with their original goldens, along with the finite thumbnail cases below.

## Target dependencies and remaining behavior

The target builds. Ordinary PNG and JPEG decoding uses libpng and
libjpeg-turbo with the observed JPEG provider color conversion. The controlled
`jpeg_ycbcr_rounding` and `apng_over_rounding_rows` probes passed their
individual target runs. RGB, gray and indexed image drawing uses the bitmap
compositing path; CMYK color conversion still awaits the GenericCMYK-to-sRGB
transform (`decode_jpeg_cmyk`). Its independent provider probe passes,
and a direct target call with the new ramp fixture now records the reversed
decode array and complemented bytes from `jpeg_cmyk_drawn_ramps`.

The complete PNG and JPEG subsampling row probes establish the sizes and
general filter behavior. The remaining exact coefficient and rounding
differences are tracked below. The old partial-frame
`frame_order_png_over` oracle record expects 135 in sequential frame 2
and 134 in last-first frame 2 at the same untouched red sample. A direct
target call records 134 in both orders; the new full-frame APNG rounding
probe passes with both orders identical.

The target lacks the CoreFoundation module imported by the following public
probes. For pixel readback, CoreGraphics exposes provider data as Foundation
Data, so the probe author can measure the provider bytes directly. The
ordinary PNG and JPEG decode and independent provider probes now use Data,
as do the APNG frame and PNG/JPEG subsampling probes. Their original
provider and drawn samples are preserved in refreshed goldens. The float
and cache option probes and later PNG frame probe now also read provider
bytes through Data; their refreshed goldens are committed.
The following list identifies the remaining CoreFoundation-import dependencies.

  `decode_gif`,
  `decode_webp`, `decode_webp_lossy`, `decode_webp_translucent`,
  `frame_composition_gif_0`,
  `frame_composition_gif_1`, `frame_composition_gif_2`, `frame_composition_gif_background`, `frame_composition_gif_previous`,
  `frame_composition_webp_0`,
  `frame_composition_webp_background`, `frame_composition_webp_over`, `frame_composition_webp_source`, `frame_order_gif_background`,
  `frame_order_gif_previous`,
  `frame_order_webp_background`, `frame_order_webp_over`, `frame_order_webp_source`,
  `gif_extra`, `gif_header`, `gif_middle`, `gif_no_loop_extension`,
  `gif_short`, `gif_signature`, `incremental_empty`, `incremental_options_correct`,
  `incremental_options_empty_hint`, `incremental_options_empty_options`, `incremental_options_nil_options`, `incremental_options_numeric`,
  `incremental_options_unknown`, `incremental_options_unknown_option`, `incremental_options_wrong`, `incremental_replace_format_after_final`,
  `incremental_replace_format_before_final`, `invalid_empty`, `invalid_one`, `invalid_text`,
  `invalid_zeros`, `jpeg_extra`, `jpeg_header`, `jpeg_middle`,
  `jpeg_short`, `jpeg_signature`, `later_frame_gif`,
  `later_frame_webp`, `later_thumbnail_gif`, `later_thumbnail_png`, `later_thumbnail_webp`,
  `mutable_data_ownership`,
  `partial_retained_interlaced`,
  `partial_retained_jpeg`, `partial_retained_png`, `png_extra`, `png_header`,
  `png_middle`, `png_short`, `png_signature`, `png_wrong_header_crc`,
  `png_wrong_pixel_crc`, `png_zero_width`, `properties_gif`, `properties_gif_local_color_map`,
  `properties_gif_offset_frame`, `properties_gif_sequence_0`, `properties_gif_sequence_10`, `properties_gif_sequence_100`,
  `properties_gif_sequence_110`, `properties_gif_sequence_20`, `properties_gif_sequence_49`, `properties_gif_sequence_50`,
  `properties_gif_sequence_500`, `properties_gif_sequence_51`, `properties_gif_sequence_90`, `properties_gif_sequence_99`,
  `properties_jpeg`, `properties_jpeg_cmyk`, `properties_jpeg_conflicting_density`, `properties_jpeg_conflicting_dimensions`,
  `properties_jpeg_density_0`, `properties_jpeg_density_1`, `properties_jpeg_density_2`, `properties_jpeg_exif_thumbnail`,
  `properties_jpeg_gray`, `properties_jpeg_no_jfif`, `properties_jpeg_odd_subsample_2`, `properties_jpeg_odd_subsample_4`,
  `properties_jpeg_odd_subsample_8`, `properties_jpeg_orientation_0`, `properties_jpeg_orientation_1`, `properties_jpeg_orientation_2`,
  `properties_jpeg_orientation_3`, `properties_jpeg_orientation_4`, `properties_jpeg_orientation_5`, `properties_jpeg_orientation_6`,
  `properties_jpeg_orientation_7`, `properties_jpeg_orientation_8`, `properties_jpeg_orientation_9`, `properties_jpeg_progressive`,
  `properties_png`, `properties_png_cache_false`, `properties_png_cache_immediate_false`, `properties_png_cache_immediate_true`,
  `properties_png_cache_true`, `properties_png_chrm_72`, `properties_png_gama_69`, `properties_png_gray`,
  `properties_png_gray_alpha`, `properties_png_gray_trns`, `properties_png_interlaced`, `properties_png_itxt_88`,
  `properties_png_mono`, `properties_png_odd_subsample_2`, `properties_png_odd_subsample_4`, `properties_png_odd_subsample_8`,
  `properties_png_orientation_1`, `properties_png_orientation_2`, `properties_png_orientation_3`, `properties_png_orientation_4`,
  `properties_png_orientation_5`, `properties_png_orientation_6`, `properties_png_orientation_7`, `properties_png_orientation_8`,
  `properties_png_orientation_9`, `properties_png_palette`, `properties_png_palette_transparency`, `properties_png_phys_70`,
  `properties_png_phys_71`, `properties_png_rgb16`, `properties_png_rgb16_float_false`, `properties_png_rgb16_float_true`,
  `properties_png_rgb_trns`, `properties_png_rgba`, `properties_png_sequence_0`, `properties_png_sequence_10`,
  `properties_png_sequence_100`, `properties_png_sequence_110`, `properties_png_sequence_20`, `properties_png_sequence_49`,
  `properties_png_sequence_50`, `properties_png_sequence_500`, `properties_png_sequence_51`, `properties_png_sequence_90`,
  `properties_png_sequence_99`, `properties_png_sequence_zero_denominator`, `properties_png_sixteen_gray`, `properties_png_srgb_73`,
  `properties_png_srgb_74`, `properties_png_srgb_75`, `properties_png_srgb_76`, `properties_png_text_77`,
  `properties_png_text_78`, `properties_png_text_79`, `properties_png_text_80`, `properties_png_text_81`,
  `properties_png_text_82`, `properties_png_text_83`, `properties_png_text_84`, `properties_png_text_85`,
  `properties_png_text_86`, `properties_png_text_87`, `properties_png_translucent`, `properties_webp`,
  `properties_webp_lossy`, `properties_webp_offset_frame`, `properties_webp_sequence_0`, `properties_webp_sequence_10`,
  `properties_webp_sequence_100`, `properties_webp_sequence_11`, `properties_webp_sequence_110`, `properties_webp_sequence_12`,
  `properties_webp_sequence_13`, `properties_webp_sequence_14`, `properties_webp_sequence_15`, `properties_webp_sequence_16`,
  `properties_webp_sequence_17`, `properties_webp_sequence_18`, `properties_webp_sequence_19`, `properties_webp_sequence_20`,
  `properties_webp_sequence_49`, `properties_webp_sequence_50`, `properties_webp_sequence_500`, `properties_webp_sequence_51`,
  `properties_webp_sequence_90`, `properties_webp_sequence_99`, `properties_webp_translucent`, `sequence_loop_gif_one`,
  `sequence_loop_gif_three`, `sequence_loop_gif_zero`, `sequence_loop_png_one`, `sequence_loop_png_three`,
  `sequence_loop_png_zero`, `sequence_loop_webp_one`, `sequence_loop_webp_three`, `sequence_loop_webp_zero`,
  `source_identity`, `source_options_empty`, `source_options_numeric_hint`, `source_options_unknown`,
  `subsample_gif_0`, `subsample_gif_1`, `subsample_gif_16`, `subsample_gif_2`,
  `subsample_gif_3`, `subsample_gif_4`, `subsample_gif_8`, `subsample_gif_minus2`,
  `subsample_webp_0`, `subsample_webp_1`,
  `subsample_webp_16`, `subsample_webp_2`, `subsample_webp_3`, `subsample_webp_4`,
  `subsample_webp_8`, `subsample_webp_minus2`, `thumbnail_gif_absent`, `thumbnail_gif_always`,
  `thumbnail_gif_disabled`, `thumbnail_gif_none`, `thumbnail_jpeg_absent`, `thumbnail_jpeg_always`,
  `thumbnail_jpeg_disabled`, `thumbnail_jpeg_embedded_absent`, `thumbnail_jpeg_embedded_absent_max_10`, `thumbnail_jpeg_embedded_absent_max_30`,
  `thumbnail_jpeg_embedded_always`, `thumbnail_jpeg_embedded_always_max_10`, `thumbnail_jpeg_embedded_always_max_30`, `thumbnail_jpeg_embedded_disabled`,
  `thumbnail_jpeg_embedded_disabled_max_10`, `thumbnail_jpeg_embedded_disabled_max_30`, `thumbnail_jpeg_embedded_none`, `thumbnail_jpeg_embedded_none_max_10`,
  `thumbnail_jpeg_embedded_none_max_30`, `thumbnail_jpeg_exif_absent`, `thumbnail_jpeg_exif_absent_max_240`, `thumbnail_jpeg_exif_absent_max_80`,
  `thumbnail_jpeg_exif_always`, `thumbnail_jpeg_exif_always_max_240`, `thumbnail_jpeg_exif_always_max_80`, `thumbnail_jpeg_exif_disabled`,
  `thumbnail_jpeg_exif_disabled_max_240`, `thumbnail_jpeg_exif_disabled_max_80`, `thumbnail_jpeg_exif_none`, `thumbnail_jpeg_exif_none_max_240`,
  `thumbnail_jpeg_exif_none_max_80`, `thumbnail_jpeg_exif_without_primary_scan`, `thumbnail_jpeg_none`, `thumbnail_orientation_1_false`,
  `thumbnail_orientation_1_true`, `thumbnail_orientation_2_false`, `thumbnail_orientation_2_omitted`, `thumbnail_orientation_2_true`,
  `thumbnail_orientation_3_false`, `thumbnail_orientation_3_omitted`, `thumbnail_orientation_3_true`, `thumbnail_orientation_4_false`,
  `thumbnail_orientation_4_omitted`, `thumbnail_orientation_4_true`, `thumbnail_orientation_5_false`, `thumbnail_orientation_5_omitted`,
  `thumbnail_orientation_5_true`, `thumbnail_orientation_6_false`, `thumbnail_orientation_6_omitted`, `thumbnail_orientation_6_true`,
  `thumbnail_orientation_7_false`, `thumbnail_orientation_7_omitted`, `thumbnail_orientation_7_true`, `thumbnail_orientation_8_false`,
  `thumbnail_orientation_8_omitted`, `thumbnail_orientation_8_true`, `thumbnail_png_absent`, `thumbnail_png_always`,
  `thumbnail_png_disabled`, `thumbnail_png_none`, `thumbnail_png_phys_70_false`, `thumbnail_png_phys_70_true`,
  `thumbnail_png_phys_71_false`, `thumbnail_png_phys_71_true`, `thumbnail_webp_absent`, `thumbnail_webp_always`,
  `thumbnail_webp_disabled`, `thumbnail_webp_none`, `webp_extra`, `webp_header`,
  `webp_middle`, `webp_short`, `webp_signature`.

## Previous follow-up target verdicts

That target build passed. In 57 individual public target runs, 42
passed and 15 did not. All 18 ordinary PNG and JPEG independent provider
probes passed. All original ordinary PNG and JPEG decode probes except
`decode_jpeg_cmyk` passed, including their drawn checks. The CMYK probe
trapped in `CGContext.draw(_:in:byTiling:)`, awaiting GenericCMYK color
conversion. Its `decode_jpeg_cmyk_provider` probe passed.

`jpeg_ycbcr_rounding`, `apng_over_rounding_rows`,
`subsample_png_impulse_even_rows`, `subsample_png_impulse_odd_rows`,
`source_png`, `source_jpeg` and `compile_uikit_import_visibility` also
passed. The following ten row probes failed exact comparisons:

- `subsample_jpeg_alternating_even_rows`, `subsample_jpeg_alternating_odd_rows`,
  `subsample_jpeg_gradient_even_rows`, `subsample_jpeg_gradient_odd_rows`,
  `subsample_jpeg_impulse_even_rows`, `subsample_jpeg_impulse_odd_rows`.
  The reduced transform shape matches the observed block-local support,
  but exact coefficient arithmetic and inverse-transform rounding remain
  unresolved. The controlled YCbCr conversion fixture matches.
- `subsample_png_alternating_even_rows`, `subsample_png_alternating_odd_rows`,
  `subsample_png_gradient_even_rows`, `subsample_png_gradient_odd_rows`.
  The five-lobe candidate matches the impulse rows, but filter coefficients,
  intermediate quantization and edge treatment still differ. The odd and
  even impulse rows distinguish fractional and integral horizontal scaling
  from the current pass order; mixed-parity dimensions would settle the
  cause.

The other four individual failures in that run were build errors:
`apng_default_excluded`, `frame_order_png_over`, `subsample_jpeg_odd_8`
and `subsample_png_2`. Their Data-based repairs now compile.

## Previous follow-up target verdicts

In 46 individual public target runs, 36 passed and ten did not. All 34
repaired legacy probes compiled and 30 passed. The remaining legacy
failures are:

- `apng_default_excluded` previously returned green (80,220,120) at
  index zero rather than the oracle's purple (105,40,190). The new
  separate-default indexing observations settle this mismatch and the
  probe now passes.
- `frame_order_png_over`: sequential frame 2 has red 134 on the target
  versus 135 on the oracle. The other recorded access order has 134.
- `subsample_jpeg_odd_4`: the first provider red byte is 206 rather than
  207. `subsample_png_16`: two blue bytes are 79 and 87 rather than 80
  and 86. The coefficient and resampling precision differences remain
  outstanding as in the earlier row probes.

The new grayscale unit-coefficient probe `jpeg_gray_ac_unit` passes.
The remaining controlled rows fail exact comparison:

- `jpeg_gray_ac_half_dc`, `jpeg_gray_ac_large`,
  `jpeg_gray_ac_negative`, `jpeg_gray_ac_positive`. The mathematical
  inverse transform differs by a byte near rounding boundaries; the
  single-frequency fixtures do not establish the intermediate rounding
  rule for arbitrary combinations.

The fourteen individual reruns at the decode-on-target review each
reported 0/1 PASS. The judge's first differing provider byte for each
probe is below. Row and byte offsets are zero-based and omit stride
padding; the grayscale coefficient probes record native-resolution `rows`.

| Probe | Factor | Row | Byte | Oracle | Target |
| --- | ---: | ---: | ---: | ---: | ---: |
| `subsample_jpeg_alternating_even_rows` | 2 | 0 | 8 | 124 | 123 |
| `subsample_jpeg_alternating_odd_rows` | 2 | 0 | 8 | 124 | 123 |
| `subsample_jpeg_gradient_even_rows` | 1 | 2 | 32 | 65 | 66 |
| `subsample_jpeg_gradient_odd_rows` | 1 | 0 | 12 | 23 | 22 |
| `subsample_jpeg_impulse_even_rows` | 1 | 1 | 20 | 1 | 0 |
| `subsample_jpeg_impulse_odd_rows` | 1 | 1 | 20 | 1 | 0 |
| `subsample_png_alternating_even_rows` | 16 | 0 | 0 | 130 | 128 |
| `subsample_png_alternating_odd_rows` | 2 | 9 | 1 | 127 | 128 |
| `subsample_png_gradient_even_rows` | 2 | 2 | 42 | 118 | 117 |
| `subsample_png_gradient_odd_rows` | 2 | 7 | 18 | 105 | 106 |
| `jpeg_gray_ac_half_dc` | 1 | 0 | 59 | 122 | 121 |
| `jpeg_gray_ac_large` | 1 | 0 | 8 | 106 | 105 |
| `jpeg_gray_ac_negative` | 1 | 0 | 38 | 130 | 129 |
| `jpeg_gray_ac_positive` | 1 | 0 | 33 | 130 | 129 |

`jpeg_cmyk_conversion_ramps` traps in
`CGColor.converted(to:intent:options:)`, and `jpeg_cmyk_drawn_ramps`
traps in `CGContext.draw(_:in:byTiling:)`. The ramps leave the
four-dimensional color transform and the byte quantization of the drawing
path unresolved. The direct target ramp call gives the observed
1392 × 8, 8-bit-per-component, 32-bit-per-pixel layout and stride 5568,
the decode array [1,0,1,0,1,0,1,0] and the first complemented provider
pixel [255,255,255,255].

The five regression runs `decode_jpeg_gray`,
`decode_jpeg_gray_provider`, `decode_jpeg_cmyk_provider`,
`jpeg_ycbcr_rounding` and `source_jpeg` all passed. The final build and
the separate final reruns of `jpeg_gray_ac_unit`, `decode_jpeg_gray_provider`,
`jpeg_ycbcr_rounding` and `decode_jpeg_cmyk_provider` passed after
clamping the inverse-transform result before byte conversion.

## Latest target verdicts

The target build passed. Of 21 individual public target runs, 20 passed.
All 15 new or repaired probes passed, including the three separate-default
APNG fixtures, the Adobe-marker CMYK comparison and the repaired float,
cache-option and later-frame probes. The previously failing
`apng_default_excluded` now passes, as do `source_png`, `source_jpeg`,
`decode_jpeg_cmyk_provider` and `frame_order_png_background`.
The only failure in this selection is the previously recorded
`frame_order_png_over` (sequential frame 2 expected red 135, got 134).
The exact subsampling, grayscale inverse-transform and GenericCMYK
color-conversion failures recorded above remain outstanding.

The list above names the 288 public sources that still have
CoreFoundation import dependencies.

The supported-identifier inventory is declared; GIF and WebP image and frame
decoding remain outstanding. Thumbnail creation, detailed image properties and
the remaining incremental transitions also remain outstanding. The initial full public-area judge exited 2 after its limit of 200 build retries.
It reported 200 of 642 probes excluded by compiler diagnostics, with the first
failure at `apng_default_excluded.swift:4:13` (`no such module 'CoreFoundation'`).
It did not run the remaining probes or print a final pass count. The list
above names the public probes that still have this import dependency
after the PNG and JPEG decode, subsampling and APNG probe repairs. `source_identity` additionally requires CFGetTypeID, and
`mutable_data_ownership` requires the mutable CFData bridge. `class_reflection`
awaits the foreign Swift class names of CGImageSourceRef and CFArrayRef.

The earlier individual public target verdicts for `supported_identifiers`,
`CGImageSourceStatus_reflection` and `CGImagePropertyOrientation_reflection`
were 1/1 PASS each. `source_gif` and `source_webp` each reported 0/1 PASS
with an unimplemented `CGImageSourceGetCount` trap. `class_reflection`
reported 0/1 PASS because the source and array have different reflected class
names.

The following additional public probes exercise the deferred behaviors
without the CoreFoundation imports. They did not receive individual verdicts
in the area run; the names identify the remaining implementation scope.



- Incremental loading

  `incremental_gif_after_final`, `incremental_gif_cut_final`, `incremental_gif_final`, `incremental_gif_fresh`,
  `incremental_gif_growing`, `incremental_gif_shorter`, `incremental_gif_suffix`, `incremental_gif_two_frame_fresh`,
  `incremental_gif_two_frame_growing`, `incremental_jpeg_after_final`, `incremental_jpeg_cut_final`, `incremental_jpeg_final`,
  `incremental_jpeg_fresh`, `incremental_jpeg_growing`, `incremental_jpeg_progressive_fresh`, `incremental_jpeg_progressive_growing`,
  `incremental_jpeg_shorter`, `incremental_jpeg_suffix`, `incremental_png_after_final`, `incremental_png_cut_final`,
  `incremental_png_final`, `incremental_png_fresh`, `incremental_png_growing`, `incremental_png_shorter`,
  `incremental_png_suffix`, `incremental_webp_after_final`, `incremental_webp_cut_final`, `incremental_webp_final`,
  `incremental_webp_fresh`, `incremental_webp_growing`, `incremental_webp_shorter`, `incremental_webp_suffix`.

- Thumbnail sizing

  `thumbnail_limit_0`, `thumbnail_limit_1`, `thumbnail_limit_12_5`, `thumbnail_limit_15`,
  `thumbnail_limit_24`, `thumbnail_limit_48`, `thumbnail_limit_64`, `thumbnail_limit_7`,
  `thumbnail_limit_aspect_2_96_1`, `thumbnail_limit_aspect_2_96_24`, `thumbnail_limit_aspect_2_96_8`, `thumbnail_limit_aspect_96_2_1`,
  `thumbnail_limit_aspect_96_2_24`, `thumbnail_limit_aspect_96_2_8`, `thumbnail_limit_infinity`, `thumbnail_limit_minus1`,
  `thumbnail_limit_nan`, `thumbnail_limit_negative_infinity`, `thumbnail_limit_string`.

The non-finite thumbnail inputs `thumbnail_limit_infinity`,
`thumbnail_limit_negative_infinity`, and `thumbnail_limit_nan` remain in
the sizing group with their goldens unchanged.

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

## Decode remainder verdicts (2026-12-22)

The target build passed with zero errors and warnings. The twenty public
probes below were run one at a time and all remain failing with their goldens.
Rows and bytes are zero-based and omit stride padding. The letters refer to
the list under the table. The memo's Not probed section says what the records
show so far.

| Probe | Where (first difference) | Oracle records | Target gives | Observation that would settle the rule |
| --- | --- | --- | --- | --- |
| `frame_order_png_over` | `sequential_2_provider`, sample 5, red | 135 | 134 | A |
| `decode_jpeg_cmyk` | `image_drawn`, first sample | (0.733333, 0.27451, 0.282353, 1) | trap in `CGContext.draw(_:in:byTiling:)` | B and C |
| `jpeg_cmyk_conversion_ramps` | `rgb_0` | (1, 0.998662, 0.996269, 1) | trap in `CGColor.converted(to:intent:options:)` | B |
| `jpeg_cmyk_drawn_ramps` | `drawn`, first pixel | (255, 255, 254, 255) | trap in `CGContext.draw(_:in:byTiling:)` | B and C |
| `jpeg_gray_ac_half_dc` | row 0, byte 59 | 122 | 121 | D |
| `jpeg_gray_ac_large` | row 0, byte 8 | 106 | 105 | D |
| `jpeg_gray_ac_negative` | row 0, byte 38 | 130 | 129 | D |
| `jpeg_gray_ac_positive` | row 0, byte 33 | 130 | 129 | D |
| `subsample_jpeg_alternating_even_rows` | factor 2, row 0, byte 8 | 124 | 123 | E |
| `subsample_jpeg_alternating_odd_rows` | factor 2, row 0, byte 8 | 124 | 123 | E |
| `subsample_jpeg_gradient_even_rows` | factor 1, row 2, byte 32 | 65 | 66 | D, then E |
| `subsample_jpeg_gradient_odd_rows` | factor 1, row 0, byte 12 | 23 | 22 | D, then E |
| `subsample_jpeg_impulse_even_rows` | factor 1, row 1, byte 20 | 1 | 0 | D, then E |
| `subsample_jpeg_impulse_odd_rows` | factor 1, row 1, byte 20 | 1 | 0 | D, then E |
| `subsample_jpeg_odd_4` | `image_provider`, sample 0, red | 207 | 206 | E |
| `subsample_png_alternating_even_rows` | factor 16, row 0, byte 0 | 130 | 128 | F |
| `subsample_png_alternating_odd_rows` | factor 2, row 9, byte 1 | 127 | 128 | F |
| `subsample_png_gradient_even_rows` | factor 2, row 2, byte 42 | 118 | 117 | F |
| `subsample_png_gradient_odd_rows` | factor 2, row 7, byte 18 | 105 | 106 | F |
| `subsample_png_16` | `image_provider`, samples 0 and 1, blue | 80 and 86 | 79 and 87 | F |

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
- D, the full-scale inverse transform: grayscale blocks with one coefficient at
  many magnitudes and with two coefficients, including samples near 0 and 255.
- E, the scaled JPEG inverse transform: the D blocks in grayscale at factors 2,
  4 and 8, at even and odd dimensions, then the same blocks in one color
  component at a time.
- F, the PNG reduction filter: single impulses of several amplitudes at every
  position modulo the factor, edges included, in rows and in columns, at factors
  2 to 16, with widths and heights of mixed parity to separate the pass order.
- Review finding open, not verified against the oracle: `Sources/ImageIO/GIFAnimation.swift`:150: Open, not verified against the oracle: CGImageSourceCreateImageAtIndex on a GIF whose first or a later frame rectangle extends beyond the logical screen (image size and samples). The target keeps the screen size and clips the frame.
