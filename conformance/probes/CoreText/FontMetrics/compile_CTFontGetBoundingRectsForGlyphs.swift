// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_CTFontGetBoundingRectsForGlyphs(_ r: Recorder) {
    let _: (CTFont, CTFontOrientation, UnsafePointer<CGGlyph>, UnsafeMutablePointer<CGRect>?, CFIndex) -> CGRect = CTFontGetBoundingRectsForGlyphs
    r.record("compiled", true)
}
