// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGPathDrawingMode_fillStroke(_ r: Recorder) {
    let value: CGPathDrawingMode = .fillStroke
    _ = value
    r.record("compiles", true)
}
