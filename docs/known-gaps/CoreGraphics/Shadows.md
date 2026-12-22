<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Shadows gaps

The area is judged on the Nashi target: 173 of its 186 public probes pass.

## Failing: large blurs

The 13 probes of M13 are measurements of a blurred shadow. The target filters with a Gaussian cut
off at the radius, its standard deviation half of it ([spec memo](../../spec/CoreGraphics/Shadows.md#implementation)).
At these radii it gives more than the oracle by more than the tolerance of one byte. Nothing is
fitted to these values. The table gives the alpha bytes at the first index of the largest
difference in each record.

| Probe | Row: index, oracle, target | Row samples off by more than 1 (of 736) | Column: index, oracle, target | Column samples off by more than 1 (of 512) |
|---|---|---:|---|---:|
| `m13_large_blur_48` | 161: 197, 199 | 188 | 73: 167, 169 | 324 |
| `m13_large_blur_64` | 146: 134, 136 | 212 | 73: 157, 159 | 314 |
| `m13_large_blur_72` | 144: 127, 129 | 226 | 70: 145, 147 | 328 |
| `m13_large_blur_80` | 191: 227, 230 | 258 | 128: 244, 247 | 334 |
| `m13_large_blur_96` | 233: 249, 253 | 276 | 131: 236, 240 | 406 |
| `m13_large_blur_100` | 189: 210, 213 | 274 | 129: 233, 236 | 352 |
| `m13_large_blur_112` | 197: 212, 216 | 304 | 123: 219, 223 | 422 |
| `m13_large_blur_128` | 251: 244, 249 | 342 | 134: 220, 225 | 472 |
| `m13_large_blur_160` | 165: 152, 156 | 376 | 223: 233, 238 | 448 |
| `m13_large_blur_192` | 233: 204, 209 | 424 | 189: 197, 202 | 482 |
| `m13_large_blur_256` | 249: 159, 164 | 487 | 200: 154, 159 | 508 |
| `m13_large_blur_500` | 35: 38, 41 | 598 | 219: 58, 61 | 470 |
| `m13_large_blur_1000` | 61: 14, 16 | 187 | 42: 14, 16 | 114 |

## Not covered by a golden

The cases are under "Not probed" in the [spec memo](../../spec/CoreGraphics/Shadows.md#not-probed).
The process ends as unimplemented for `setShadow` with a color in a context made by
`UIGraphicsImageRenderer` or `UIGraphicsBeginImageContextWithOptions` and in the context that
`CALayer.display()` gives `draw(in:)`, whose base spaces are their owners', and for a finite blur
above 1000. A layer's
own bitmap is that of the context, so what is drawn in a layer outside the bitmap casts no shadow.

- Review finding open, not verified against the oracle: `docs/spec/CoreGraphics/Shadows.md`:568: CALayer.render(in:) into a bitmap context that has a shadow set, for a layer with a background color, contents and sublayers: whether each drawn piece casts its own shadow or the tree casts one, is not observed.
