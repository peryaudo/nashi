// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGContext_strokeEllipse_in(_ r: Recorder) {
    let call: (CGContext, CGRect) -> Void = { value, a0 in value.strokeEllipse(in: a0) }
    _ = call
    r.record("compiles", true)
}
