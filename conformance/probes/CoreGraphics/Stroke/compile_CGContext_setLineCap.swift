// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGContext_setLineCap(_ r: Recorder) {
    let call: (CGContext, CGLineCap) -> Void = { value, a0 in value.setLineCap(a0) }
    _ = call
    r.record("compiles", true)
}
