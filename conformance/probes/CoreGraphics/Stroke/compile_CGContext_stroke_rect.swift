// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGContext_stroke_rect(_ r: Recorder) {
    let call: (CGContext, CGRect) -> Void = { value, a0 in value.stroke(a0) }
    _ = call
    r.record("compiles", true)
}
