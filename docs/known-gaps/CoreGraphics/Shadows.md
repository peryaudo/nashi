<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Shadows gaps

The area is judged on the Nashi target: all 186 of its public probes pass.

## Not covered by a golden

The cases are under "Not probed" in the [spec memo](../../spec/CoreGraphics/Shadows.md#not-probed).
The process ends as unimplemented for `setShadow` with a color in a context made by
`UIGraphicsImageRenderer` or `UIGraphicsBeginImageContextWithOptions` and in the context that
`CALayer.display()` gives `draw(in:)`, whose base spaces are their owners', and for a finite blur
above 1000. A layer's
own bitmap is that of the context, so what is drawn in a layer outside the bitmap casts no shadow.

- Review finding open, not verified against the oracle: `docs/spec/CoreGraphics/Shadows.md`:568: CALayer.render(in:) into a bitmap context that has a shadow set, for a layer with a background color, contents and sublayers: whether each drawn piece casts its own shadow or the tree casts one, is not observed.
