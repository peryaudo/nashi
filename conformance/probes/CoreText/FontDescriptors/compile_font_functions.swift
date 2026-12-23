// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_compile_font_functions(_ r: Recorder) {
    let _: (CTFontDescriptor, CGFloat, UnsafePointer<CGAffineTransform>?) -> CTFont = CTFontCreateWithFontDescriptor
    let _: (CTFont) -> CTFontDescriptor = CTFontCopyFontDescriptor
    let _: (CTFont) -> CTFontSymbolicTraits = CTFontGetSymbolicTraits
    let _: (CTFont) -> CFDictionary = CTFontCopyTraits
    let _: (CTFont, CGFloat, UnsafePointer<CGAffineTransform>?, CTFontSymbolicTraits, CTFontSymbolicTraits) -> CTFont? = CTFontCreateCopyWithSymbolicTraits
    let _: (CTFont, CGFloat, UnsafePointer<CGAffineTransform>?, CFString) -> CTFont? = CTFontCreateCopyWithFamily
    let _: (CTFont) -> CFIndex = CTFontGetGlyphCount
    let _: (CTFont) -> CFCharacterSet = CTFontCopyCharacterSet
    let _: (CTFont, CTFontTableTag, CTFontTableOptions) -> CFData? = CTFontCopyTable
    r.record("compiled", true)
}
