// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreText_LineDrawing_compile_typealias_CGGlyph(_ r: Recorder) {
    let _: CGFontIndex.Type = CGGlyph.self
    let _: CGGlyph.Type = CGFontIndex.self
    r.record("compiled", true)
}
