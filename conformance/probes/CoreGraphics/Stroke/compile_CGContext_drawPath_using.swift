// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGContext_drawPath_using(_ r: Recorder) {
    let call: (CGContext, CGPathDrawingMode) -> Void = { value, a0 in value.drawPath(using: a0) }
    _ = call
    r.record("compiles", true)
}
