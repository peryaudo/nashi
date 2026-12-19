# CoreGraphics raster trial

ADR-0252 calls for a comparison of the system FreeType outline rasterizer with
pixman compositing and Blend2D, with and without JIT. This is a test-only
experiment. No framework code participates. The source of the geometry is the
public probes under `conformance/probes/CoreGraphics/{EdgeCoverage,BitmapContext}/`
and the observed bitmap bytes are from the corresponding public goldens.

## Versions, licenses and build

Measured on this Linux x86_64 machine with Ubuntu GCC 13.3.0, Release builds,
12 parallel compiler jobs for Blend2D. Sizes are file lengths in bytes of the
shared libraries and the experiment executables (unstripped). Times are elapsed
seconds from GNU time. FreeType and pixman were already installed, so their
library build times were unavailable; the measured time is for compiling and
linking the experiment using those system libraries.

| Pipeline | Version | Library bytes | Library build seconds | Trial executable bytes | Trial build seconds |
|---|---|---:|---:|---:|---:|
| FreeType/pixman | FreeType 2.13.2 (pkg-config 26.1.20), pixman 0.42.2 | 833608 + 710832 | preinstalled | 31392 | 0.62 |
| Blend2D JIT | 0.11.4, bundled AsmJit 1.13.0 | 3009880 | 42.42 | 31304 | 0.68 |
| Blend2D no JIT | 0.11.4 | 2194352 | 32.38 | 31304 | 0.69 |

License files examined:

- FreeType: `/usr/share/doc/libfreetype-dev/copyright` (FTL for FreeType;
  upstream dual license includes GPL, the trial uses FTL).
- pixman: `/usr/share/doc/libpixman-1-dev/copyright` (MIT-style permission notice).
- Blend2D: `blend2d/LICENSE.md` in the release archive (Zlib).
- AsmJit: `blend2d/3rdparty/asmjit/LICENSE.md` in that archive (Zlib).

The official release archive
[blend2d-0.11.4.zip](https://blend2d.com/download/blend2d-0.11.4.zip)
includes AsmJit. Its SHA-256 is
`cf6dc673b5c4b87c41600919772b11e2ff1f74a3ffb2b1adb1fe080f6e315732`.
Both builds used this same archive. The no-JIT compile flags contain
`-DBL_BUILD_NO_JIT`; the JIT build does not.

Reproduce from an item worktree (use the prescribed long-run runner for the
CMake builds). The temporary directory must be fresh for comparable build times.

```sh
trial=$(mktemp -d)
curl -fL https://blend2d.com/download/blend2d-0.11.4.zip -o "$trial/blend2d.zip"
printf '%s  %s\n' cf6dc673b5c4b87c41600919772b11e2ff1f74a3ffb2b1adb1fe080f6e315732 "$trial/blend2d.zip" | sha256sum -c
unzip -q "$trial/blend2d.zip" -d "$trial"
cmake -S "$trial/blend2d" -B "$trial/jit" -DCMAKE_BUILD_TYPE=Release -DBLEND2D_NO_JIT=OFF
cmake --build "$trial/jit" -j 12
cmake -S "$trial/blend2d" -B "$trial/nojit" -DCMAKE_BUILD_TYPE=Release -DBLEND2D_NO_JIT=ON
cmake --build "$trial/nojit" -j 12
c++ -O2 -std=c++17 tools/raster-trial/render.cpp $(pkg-config --cflags --libs freetype2 pixman-1) -o "$trial/ft"
for mode in jit nojit; do
    c++ -O2 -std=c++17 -DUSE_BLEND -I"$trial/blend2d/src" tools/raster-trial/render.cpp \
        -L"$trial/$mode" -Wl,-rpath,"$trial/$mode" -lblend2d -o "$trial/blend-$mode"
done
python3 tools/raster-trial/compare.py "$trial/ft" "$trial/blend-jit" "$trial/blend-nojit"
```

## Method

The replay supplies equivalent contours in user space to both rasterizers.
Rectangles and triangles have straight edges. Ellipses and rounded corners use
the usual cubic approximation of a quarter ellipse with control tangent length
4(sqrt(2)-1)/3 times the radius. Rounded radii are independently clamped to
half the corresponding side, based on BitmapContext U24. This is an
experimental geometry choice; the exact simulator control points and curve
subdivision are still unknown (EdgeCoverage U7–U8). For each draw, FreeType
uses `FT_Outline_Get_Bitmap` on 26.6 fixed-point points, and Blend2D uses a
cleared A8 image and `fillPath` on double coordinates. Both use the same
winding or even-odd rule as requested by the scene.

The replay applies no-AA by treating any nonzero coverage as opaque (the tested
rectangles in EdgeCoverage U15–U17). Clip masks multiply and round to the
nearest byte. Pixman composites solid premultiplied colors through these masks
using its Porter-Duff operators. Blend2D composites through an A8 image with
`fillMask` and its source-over or source-copy operator. Both use the same
8-bit color inputs and alpha, and emit RGBA bytes with user-space y increasing upward and memory rows increasing downward. Empty path clips and empty
array clips retain the existing clip as observed in BitmapContext. Direct
rectangle fills and rectangle path fills deliberately use the same outlines;
the oracle distinguishes their coverage rounding (EdgeCoverage U4–U5).
Color-space conversion is approximated by the supplied components, so the
color-space scenes measure the color/compositing result of that assumption.
BitmapContext's format-first row uses ARGB byte order; the other formats use
RGBA as recorded. Caller memory is represented by a solid initial color.

Each row reports max absolute byte difference in R/G/B/A order (A alone for
alpha-only records; A/R/G/B for format-first), followed by the count of
recorded pixels in which every recorded component differs by at most two
bytes, over the total number of recorded pixels. The golden's normalized
samples are rounded back to byte values. Divide maxima by 255 to obtain
normalized errors. EdgeCoverage uses full bitmaps, BitmapContext records
selected points only; the fraction is of the recorded points, since the
goldens cannot establish the values of the unrecorded pixels. Compile probes,
enum values, context creation/stride checks and other nondrawing metadata do
not give shapes for this trial. The comparison covers 54 EdgeCoverage and 89
BitmapContext scenes, including caller memory's post-fill samples.

## Results

Both Blend2D builds produced identical per-scene maxima and counts. The
rotated rectangles differ by at most two bytes with either pipeline. The
fractional tenths rectangles favor Blend2D, while the curved edges show
substantial differences for both. In particular, changing the compositing
library does not remove the circle or rounded-rectangle discrepancy. The
BitmapContext samples are within two bytes for all three builds. These
measurements compare the stated geometry, quantization, clipping and
compositing choices; they do not establish that the rasterizers use the same
curve approximation as the simulator.

| Probe | Samples | FreeType/pixman | Blend2D JIT | Blend2D no JIT |
|---|---:|---|---|---|
| EdgeCoverage/a1_default | 64 | 0; 64/64 | 0; 64/64 | 0; 64/64 |
| EdgeCoverage/a2_should_true | 64 | 0; 64/64 | 0; 64/64 | 0; 64/64 |
| EdgeCoverage/a4_allows_true | 64 | 0; 64/64 | 0; 64/64 | 0; 64/64 |
| EdgeCoverage/a7_should_restored | 64 | 0; 64/64 | 0; 64/64 | 0; 64/64 |
| EdgeCoverage/a3_should_false | 64 | 0; 64/64 | 0; 64/64 | 0; 64/64 |
| EdgeCoverage/a5_allows_false | 64 | 0; 64/64 | 0; 64/64 | 0; 64/64 |
| EdgeCoverage/a6_allows_false_should_true | 64 | 0; 64/64 | 0; 64/64 | 0; 64/64 |
| EdgeCoverage/a8_allows_not_restored | 64 | 0; 64/64 | 0; 64/64 | 0; 64/64 |
| EdgeCoverage/a9_should_false_tie | 64 | 0; 64/64 | 0; 64/64 | 0; 64/64 |
| EdgeCoverage/a10_should_false_clip | 64 | 0; 64/64 | 0; 64/64 | 0; 64/64 |
| EdgeCoverage/u17_clip_false_fill_true | 64 | 0; 64/64 | 0; 64/64 | 0; 64/64 |
| EdgeCoverage/u17_clip_true_fill_false | 64 | 0; 64/64 | 0; 64/64 | 0; 64/64 |
| EdgeCoverage/b1_rect_quarters_opaque | 144 | 0/1/0/0; 144/144 | 0/1/0/0; 144/144 | 0/1/0/0; 144/144 |
| EdgeCoverage/b2_rect_quarters_half | 144 | 0/0/0/0; 144/144 | 0/0/0/0; 144/144 | 0/0/0/0; 144/144 |
| EdgeCoverage/b3_rect_tenths_opaque | 144 | 4/2/0/4; 142/144 | 1/1/0/1; 144/144 | 1/1/0/1; 144/144 |
| EdgeCoverage/b4_rect_tenths_path | 144 | 2/1/0/2; 144/144 | 1/1/0/1; 144/144 | 1/1/0/1; 144/144 |
| EdgeCoverage/u4_rect_direct_minus_2 | 144 | 3/2/0/3; 142/144 | 1/1/0/1; 144/144 | 1/1/0/1; 144/144 |
| EdgeCoverage/u4_rect_direct_minus_1 | 144 | 3/2/0/3; 142/144 | 1/1/0/1; 144/144 | 1/1/0/1; 144/144 |
| EdgeCoverage/u4_rect_direct_plus_1 | 144 | 4/2/0/4; 142/144 | 1/1/0/1; 144/144 | 1/1/0/1; 144/144 |
| EdgeCoverage/u4_rect_direct_plus_2 | 144 | 3/2/0/3; 143/144 | 1/1/0/1; 144/144 | 1/1/0/1; 144/144 |
| EdgeCoverage/u4_rect_path_minus_2 | 144 | 2/1/0/2; 144/144 | 1/1/0/1; 144/144 | 1/1/0/1; 144/144 |
| EdgeCoverage/u4_rect_path_minus_1 | 144 | 2/1/0/2; 144/144 | 1/1/0/1; 144/144 | 1/1/0/1; 144/144 |
| EdgeCoverage/u4_rect_path_plus_1 | 144 | 2/1/0/2; 144/144 | 1/1/0/1; 144/144 | 1/1/0/1; 144/144 |
| EdgeCoverage/u4_rect_path_plus_2 | 144 | 2/1/0/2; 144/144 | 2/1/0/2; 144/144 | 2/1/0/2; 144/144 |
| EdgeCoverage/b5_rotated_rect_opaque | 256 | 2/1/0/2; 256/256 | 2/1/0/2; 256/256 | 2/1/0/2; 256/256 |
| EdgeCoverage/b6_rotated_rect_half | 256 | 1/1/0/1; 256/256 | 1/1/0/1; 256/256 | 1/1/0/1; 256/256 |
| EdgeCoverage/u6_rotated_translation_1 | 256 | 2/1/0/2; 256/256 | 2/1/0/2; 256/256 | 2/1/0/2; 256/256 |
| EdgeCoverage/u6_rotated_translation_2 | 256 | 2/1/0/2; 256/256 | 2/1/0/2; 256/256 | 2/1/0/2; 256/256 |
| EdgeCoverage/u6_rotated_translation_3 | 256 | 2/1/0/2; 256/256 | 2/1/0/2; 256/256 | 2/1/0/2; 256/256 |
| EdgeCoverage/u6_rotated_translation_4 | 256 | 2/1/0/2; 256/256 | 2/1/0/2; 256/256 | 2/1/0/2; 256/256 |
| EdgeCoverage/b7_rounded_rect_opaque | 256 | 13/4/0/13; 229/256 | 13/5/0/13; 229/256 | 13/5/0/13; 229/256 |
| EdgeCoverage/b8_rounded_rect_half | 256 | 6/3/0/6; 232/256 | 6/3/0/6; 232/256 | 6/3/0/6; 232/256 |
| EdgeCoverage/u7_rounded_radii_2_4 | 256 | 11/4/0/11; 244/256 | 12/5/0/12; 241/256 | 12/5/0/12; 241/256 |
| EdgeCoverage/u7_rounded_radii_4_2 | 256 | 11/4/0/11; 244/256 | 12/5/0/12; 242/256 | 12/5/0/12; 242/256 |
| EdgeCoverage/b9_circle_opaque | 256 | 22/8/0/22; 217/256 | 22/8/0/22; 216/256 | 22/8/0/22; 216/256 |
| EdgeCoverage/b10_circle_half | 256 | 11/5/0/11; 218/256 | 11/5/0/11; 218/256 | 11/5/0/11; 218/256 |
| EdgeCoverage/u8_circle_explicit_path | 256 | 22/8/0/22; 217/256 | 22/8/0/22; 216/256 | 22/8/0/22; 216/256 |
| EdgeCoverage/b11_rounded_clip_opaque | 256 | 16/6/0/16; 228/256 | 17/6/0/17; 226/256 | 17/6/0/17; 226/256 |
| EdgeCoverage/b12_rounded_clip_half | 256 | 8/3/0/8; 228/256 | 9/3/0/9; 228/256 | 9/3/0/9; 228/256 |
| EdgeCoverage/b17_rounded_clip_reference | 256 | 16/6/0/16; 228/256 | 17/6/0/17; 226/256 | 17/6/0/17; 226/256 |
| EdgeCoverage/b13_rounded_clip_shared_edge | 256 | 5/2/0/5; 254/256 | 6/2/0/6; 254/256 | 6/2/0/6; 254/256 |
| EdgeCoverage/u12_shared_edge_wide_clip | 256 | 4/1/0/4; 254/256 | 5/2/0/5; 254/256 | 5/2/0/5; 254/256 |
| EdgeCoverage/u12_shared_edge_wide_shape | 256 | 9/3/0/9; 254/256 | 9/3/0/9; 254/256 | 9/3/0/9; 254/256 |
| EdgeCoverage/b14_half_circle_over_rect | 256 | 9/4/7/9; 224/256 | 8/3/8/8; 224/256 | 8/3/8/8; 224/256 |
| EdgeCoverage/b15_half_over_same_circle | 256 | 11/7/16/27; 216/256 | 11/7/16/27; 216/256 | 11/7/16/27; 216/256 |
| EdgeCoverage/b16_half_circle_over_full | 256 | 11/3/11/0; 218/256 | 11/3/11/0; 218/256 | 11/3/11/0; 218/256 |
| EdgeCoverage/u13_circle_over_opaque_three_tenths | 256 | 7/7/19/25; 216/256 | 7/6/19/25; 216/256 | 7/6/19/25; 216/256 |
| EdgeCoverage/u14_repeated_translucent_three_tenths | 256 | 7/4/5/12; 220/256 | 7/4/5/12; 219/256 | 7/4/5/12; 219/256 |
| EdgeCoverage/u13_circle_over_opaque_three_quarters | 256 | 17/9/12/29; 216/256 | 17/9/12/29; 216/256 | 17/9/12/29; 216/256 |
| EdgeCoverage/u14_repeated_translucent_three_quarters | 256 | 17/10/9/26; 216/256 | 17/10/9/26; 216/256 | 17/10/9/26; 216/256 |
| EdgeCoverage/u9_color_quarter | 144 | 0/0/0/0; 144/144 | 0/0/1/0; 144/144 | 0/0/1/0; 144/144 |
| EdgeCoverage/u9_color_three_tenths | 144 | 0/0/0/0; 144/144 | 0/0/0/0; 144/144 | 0/0/0/0; 144/144 |
| EdgeCoverage/u9_color_three_quarters | 144 | 0/0/0/0; 144/144 | 1/0/0/0; 144/144 | 1/0/0/0; 144/144 |
| EdgeCoverage/u10_color_opaque_reference | 144 | 1/1/1/0; 144/144 | 1/1/1/0; 144/144 | 1/1/1/0; 144/144 |
| BitmapContext/rounded_radii | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/rounded_half | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/rounded_zero | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/rounded_negative | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/rounded_mutable | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/rounded_above_half | 6 | 0/0/0/0; 6/6 | 0/0/0/0; 6/6 | 0/0/0/0; 6/6 |
| BitmapContext/rounded_unequal | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/rounded_one_dimension_above_half | 4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 |
| BitmapContext/rounded_both_dimensions_above_half | 4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 |
| BitmapContext/rounded_equal_radii_oblong | 4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 |
| BitmapContext/fill_ellipse | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/ellipse_path | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/open_triangle | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/closed_triangle | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/rgb_fill | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/negative_rect | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/begin_path | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/fill_discards_path | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/path_fixed_at_add | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/path_survives_state | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/singular_scale | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/alpha_clamp | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/rect_path_init | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/rect_path_transform | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/default_fill | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/row_order | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/empty_rect | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/empty_rect_height | 4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 |
| BitmapContext/empty_ellipse | 4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 |
| BitmapContext/empty_rect_array | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/empty_fill_path | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/null_rect | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/line_without_point | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/infinite_rect | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/ellipse_negative | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/ellipse_discards_path | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/translate | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/scale | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/mirror | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/rotate | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/concatenate | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/clip_bounds_transformed | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/path_transform_order | 4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 |
| BitmapContext/clip_rect | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/clip_negative_rect | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/unmatched_restore | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/clip_discards_path | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/clip_path | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/clip_intersection | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/clip_rect_union | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/clip_even_odd | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/clip_empty_rect | 4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 |
| BitmapContext/clip_empty_path | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/clip_empty_path_restricted | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/clip_empty_array | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/clip_empty_array_restricted | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/nested_rect_winding | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/nested_rect_evenOdd | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/nested_ellipse_winding | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/nested_ellipse_evenOdd | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/mutable_rect_absolute_winding | 4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 |
| BitmapContext/rect_initializer_absolute_winding | 4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 |
| BitmapContext/context_rect_absolute_winding | 4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 |
| BitmapContext/mutable_ellipse_absolute_winding | 4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 |
| BitmapContext/ellipse_initializer_absolute_winding | 4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 |
| BitmapContext/context_ellipse_absolute_winding | 4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 |
| BitmapContext/mutable_rounded_absolute_winding | 4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 |
| BitmapContext/rounded_initializer_absolute_winding | 4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 | 0/0/0/0; 4/4 |
| BitmapContext/clear_rect | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/clear_negative_rect | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/clear_normal_alpha | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/clear_state | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/copy_blend | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/alpha_product | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/alpha_replacement | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/normal_blend | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/overlapping_rects | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/nested_state | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/reset_clip | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/gray_fill | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/gray_alpha_clamp | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/rgb_clamp | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/color_spaces | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/color_device_to_srgb | 5 | 1/1/0/0; 5/5 | 0/1/0/0; 5/5 | 0/1/0/0; 5/5 |
| BitmapContext/initial_memory | 5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 | 0/0/0/0; 5/5 |
| BitmapContext/format_first | 3 | 0/0/0/0; 3/3 | 0/0/0/0; 3/3 | 0/0/0/0; 3/3 |
| BitmapContext/format_skip_last | 3 | 0/0/0/0; 3/3 | 0/0/0/0; 3/3 | 0/0/0/0; 3/3 |
| BitmapContext/format_big_endian | 3 | 0/0/0/0; 3/3 | 0/0/0/0; 3/3 | 0/0/0/0; 3/3 |
| BitmapContext/caller_memory | 2 | 0/0/0/0; 2/2 | 0/0/0/0; 2/2 | 0/0/0/0; 2/2 |
