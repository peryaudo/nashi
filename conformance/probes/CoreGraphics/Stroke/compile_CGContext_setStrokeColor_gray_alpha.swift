// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGContext_setStrokeColor_gray_alpha(_ r: Recorder) {
    let call: (CGContext, CGFloat, CGFloat) -> Void = { value, a0, a1 in value.setStrokeColor(gray: a0, alpha: a1) }
    _ = call
    r.record("compiles", true)
}
