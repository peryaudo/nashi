// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreText_LineDrawing_compile_CGTextDrawingMode_strokeClip(_ r: Recorder) {
    let _: CGTextDrawingMode = CGTextDrawingMode.strokeClip
    r.record("compiled", true)
}
