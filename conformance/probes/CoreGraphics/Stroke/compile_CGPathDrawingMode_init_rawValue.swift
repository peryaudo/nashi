// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_CGPathDrawingMode_init_rawValue(_ r: Recorder) {
    let call: (Int32) -> CGPathDrawingMode? = { CGPathDrawingMode(rawValue: $0) }
    _ = call
    r.record("compiles", true)
}
