// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_setFillColor_red_green_blue_alpha(_ r: Recorder) {
    let call: (CGContext, CGFloat, CGFloat, CGFloat, CGFloat) -> Void = { value, a0, a1, a2, a3 in value.setFillColor(red: a0, green: a1, blue: a2, alpha: a3) }
    _ = call
    r.record("compiles", true)
}
