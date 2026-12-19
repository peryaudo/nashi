// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGPathDrawingMode_eoFillStroke(_ r: Recorder) {
    let value: CGPathDrawingMode = .eoFillStroke
    _ = value
    r.record("compiles", true)
}
