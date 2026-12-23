// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreText_LineDrawing_compile_CGTextDrawingMode_rawValue(_ r: Recorder) {
    let _: KeyPath<CGTextDrawingMode, Int32> = \CGTextDrawingMode.rawValue
    r.record("compiled", true)
}
