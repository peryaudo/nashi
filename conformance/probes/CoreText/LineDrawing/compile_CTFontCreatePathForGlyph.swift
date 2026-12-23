// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_compile_CTFontCreatePathForGlyph(_ r: Recorder) {
    let _: (CTFont, CGGlyph, UnsafePointer<CGAffineTransform>?) -> CGPath? = CTFontCreatePathForGlyph
    r.record("compiled", true)
}
