// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_CTFontGetAdvancesForGlyphs(_ r: Recorder) {
    let _: (CTFont, CTFontOrientation, UnsafePointer<CGGlyph>, UnsafeMutablePointer<CGSize>?, CFIndex) -> Double = CTFontGetAdvancesForGlyphs
    r.record("compiled", true)
}
