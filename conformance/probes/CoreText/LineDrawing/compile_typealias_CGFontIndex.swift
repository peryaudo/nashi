// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreText_LineDrawing_compile_typealias_CGFontIndex(_ r: Recorder) {
    let _: UInt16.Type = CGFontIndex.self
    let _: CGFontIndex.Type = UInt16.self
    r.record("compiled", true)
}
