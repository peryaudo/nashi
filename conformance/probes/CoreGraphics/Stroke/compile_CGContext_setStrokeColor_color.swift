// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGContext_setStrokeColor_color(_ r: Recorder) {
    let call: (CGContext, CGColor) -> Void = { value, a0 in value.setStrokeColor(a0) }
    _ = call
    r.record("compiles", true)
}
