// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_type_CGPathDrawingMode(_ r: Recorder) {
    let type: CGPathDrawingMode.Type = CGPathDrawingMode.self
    _ = type
    r.record("compiles", true)
}
