// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGContext_setMiterLimit(_ r: Recorder) {
    let call: (CGContext, CGFloat) -> Void = { value, a0 in value.setMiterLimit(a0) }
    _ = call
    r.record("compiles", true)
}
