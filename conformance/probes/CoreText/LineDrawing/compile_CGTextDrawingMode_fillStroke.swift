// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreText_LineDrawing_compile_CGTextDrawingMode_fillStroke(_ r: Recorder) {
    let _: CGTextDrawingMode = CGTextDrawingMode.fillStroke
    r.record("compiled", true)
}
