// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_setFillColor_gray_alpha(_ r: Recorder) {
    let call: (CGContext, CGFloat, CGFloat) -> Void = { value, a0, a1 in value.setFillColor(gray: a0, alpha: a1) }
    _ = call
    r.record("compiles", true)
}
