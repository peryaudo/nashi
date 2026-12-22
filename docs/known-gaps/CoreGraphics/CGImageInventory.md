<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/CGImageInventory

All 53 public probes pass on the target; none is left failing. The members they name that no area
implements yet are declared and end the process with `nashiUnimplemented`: masking, the JPEG, PNG and
headroom initializers, high dynamic range, the parts of `CGBitmapInfo` and the values of
`CGImageComponentInfo` ([the memo](../../spec/CoreGraphics/CGImageInventory.md), "Not probed").

- Review finding open, not verified against the oracle: `Sources/CoreGraphics/ImageInventory.swift`:20: CGImageByteOrderInfo.order16Host and order32Host: which case each is.
