// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreText_LineDrawing_compile_CGTextDrawingMode_init_rawValue(_ r: Recorder) {
    let _: (Int32) -> CGTextDrawingMode? = CGTextDrawingMode.init(rawValue:)
    r.record("compiled", true)
}
