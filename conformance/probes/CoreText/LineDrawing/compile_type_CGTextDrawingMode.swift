// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreText_LineDrawing_compile_type_CGTextDrawingMode(_ r: Recorder) {
    let type: CGTextDrawingMode.Type = CGTextDrawingMode.self
    _ = type
    r.record("compiled", true)
}
