<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/ClipMasks

The area is judged on the Nashi target. `make conform FILTER=CoreGraphics/ClipMasks`
reports `public 207/208 PASS (1 FAIL)`.

## Failing public probes

- `clip_operation_gradient`: does not compile. It names `CGGradient` and
  `CGContext.drawLinearGradient`, which belong to another area (gradients) and are
  not declared on the target yet. The oracle records (0.309804, 0, 0.192157,
  0.501961) inside the mask and zero outside; the target gives nothing.

## Cases that end the process on the target

Each calls `nashiUnimplemented`; no golden of the area records them.

- `copy(maskingColorComponents:)`: an array with fewer than two numbers per
  component; CMYK, indexed and Lab images; 16-bit and 10-bit RGB, 16-bit float.
- Drawing a masked or keyed 16-bit float image; a masked 32-bit float image with alpha.
- `cropping(to:)` of an image whose mask has another size; drawing a masked image
  through a layer's source map when the mask is finer than the image.
- A float gray mask; an RGB clip mask of other than 8 bits or with a decode array;
  a clip mask in another color model; a decode array with equal or non-finite bounds.
- `UIImage.pngData()` and `jpegData(compressionQuality:)` of a masked or keyed image.

## Open

Not verified against the oracle. The probe set of the item is closed (PROMPT.md §7.6,
Bound of the review), so each of these waits for a later probe and oracle request.

- `masking(_:)`, unequal heights: the row rule in the memo is not established. The public
  goldens cover (image, mask) heights (3,1), (3,6), (3,3), (3,2), (1,3) and (2,3). Open:
  (1,2), (2,1), (2,5), (5,2), (4,8), (8,4) and (1,8), sampling every row of the finer
  grid, with distinct source colors and mask values per row.
- `copy(maskingColorComponents:)`, 16-bit gray: the unit conversion is not settled; the
  target compares `ceil(sample / 257)`. Open: samples 0, 1, 255, 256, 257, 258, 16449 and
  65535 with ranges [0,0], [1,1], [63,63], [64,64] and [255,255].
- `copy(maskingColorComponents:)`, negative fractional bounds: the target truncates toward
  zero. Open: 8-bit gray samples 0 and 1 with [-10,-0.5] and [-0.5,0].
- `clip(to:mask:)`, 2- and 4-bit image masks under decode [1,0]: the target applies the
  uniform scale and the decode, not the middle values recorded without a decode (memo U3).
  Open: every sample value of both depths.
- `masking(_:)`, 32-bit float source: `masking_source_float` records one `noneSkipLast`
  color under mask 0, 128 and 255, and at 128 the color is limited to the coverage, not
  multiplied by it. Open: colors below, at and above the coverage at mask 0, 64, 128 and
  255, for `noneSkipLast` and `premultipliedLast`. The target ends the process on the
  latter.
- `cropping(to:)` of a masked image whose mask has another size: the target ends the
  process. Open: a crop of a 4x3 image with an 8x6 mask and with a 2x2 mask.
- Other behavior taken without an observation: the memo's "Not probed" names the inputs
  that would settle each.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/ImageMasking.swift`:90: `CGImage.masking(_:)` and `CGContext.clip(to:mask:)` with a gray mask whose alphaInfo is noneSkipFirst (16-bit pixels, padding byte first): the target takes the coverage from the padding byte.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/ImageMasking.swift`:303: `CGContext.clip(to:mask:)` followed by a transparency layer, with `interpolationQuality` changed inside the layer before it ends: which quality scales the mask that was set before the layer.
