// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_compile_CTFontDrawGlyphs(_ r: Recorder) {
    let _: (CTFont, UnsafePointer<CGGlyph>, UnsafePointer<CGPoint>, Int, CGContext) -> Void = CTFontDrawGlyphs
    r.record("compiled", true)
}
