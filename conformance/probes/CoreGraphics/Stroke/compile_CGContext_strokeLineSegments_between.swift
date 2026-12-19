// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGContext_strokeLineSegments_between(_ r: Recorder) {
    let call: (CGContext, [CGPoint]) -> Void = { value, a0 in value.strokeLineSegments(between: a0) }
    _ = call
    r.record("compiles", true)
}
