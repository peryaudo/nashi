<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BlendModes gaps

The area is judged on the Nashi target. Three public probes still differ; they stay
unskipped:

- `alpha_only_layer_image_compositing`
- `alpha_only_layer_image_separable`
- `alpha_only_layer_image_nonseparable`

Each draws an image in a transparency layer on an alpha-only bitmap, which ends the process as
unimplemented under modes other than normal and copy. Their one image pixel does not determine
which of its values the result takes ([spec memo](../../spec/CoreGraphics/BlendModes.md#not-probed)).

Other behavior that no golden covers is listed under "Not probed" in the same memo.
