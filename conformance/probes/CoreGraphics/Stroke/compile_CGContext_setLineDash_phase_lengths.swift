// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGContext_setLineDash_phase_lengths(_ r: Recorder) {
    let call: (CGContext, CGFloat, [CGFloat]) -> Void = { value, a0, a1 in value.setLineDash(phase: a0, lengths: a1) }
    _ = call
    r.record("compiles", true)
}
