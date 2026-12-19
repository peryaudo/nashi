// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGContext_stroke_rect_width(_ r: Recorder) {
    let call: (CGContext, CGRect, CGFloat) -> Void = { value, a0, a1 in value.stroke(a0, width: a1) }
    _ = call
    r.record("compiles", true)
}
