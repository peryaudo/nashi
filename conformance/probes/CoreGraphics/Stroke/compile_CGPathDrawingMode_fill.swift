// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGPathDrawingMode_fill(_ r: Recorder) {
    let value: CGPathDrawingMode = .fill
    _ = value
    r.record("compiles", true)
}
