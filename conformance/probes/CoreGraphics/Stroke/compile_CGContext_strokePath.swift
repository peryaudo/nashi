// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGContext_strokePath(_ r: Recorder) {
    let call: (CGContext) -> Void = { value in value.strokePath() }
    _ = call
    r.record("compiles", true)
}
