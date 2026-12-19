// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGPathDrawingMode_stroke(_ r: Recorder) {
    let value: CGPathDrawingMode = .stroke
    _ = value
    r.record("compiles", true)
}
