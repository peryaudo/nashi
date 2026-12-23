// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_CTFontGetGlyphsForCharacters(_ r: Recorder) {
    let _: (CTFont, UnsafePointer<UniChar>, UnsafeMutablePointer<CGGlyph>, CFIndex) -> Bool = CTFontGetGlyphsForCharacters
    r.record("compiled", true)
}
