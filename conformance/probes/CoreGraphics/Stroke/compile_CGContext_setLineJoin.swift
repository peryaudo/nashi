// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGContext_setLineJoin(_ r: Recorder) {
    let call: (CGContext, CGLineJoin) -> Void = { value, a0 in value.setLineJoin(a0) }
    _ = call
    r.record("compiles", true)
}
