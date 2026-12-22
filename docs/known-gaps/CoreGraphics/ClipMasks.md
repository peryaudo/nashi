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

Behavior taken without an observation; the memo's "Not probed" names the inputs
that would settle each.
