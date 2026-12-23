// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_compile_descriptor_functions(_ r: Recorder) {
    let _: (CFString, CGFloat) -> CTFontDescriptor = CTFontDescriptorCreateWithNameAndSize
    let _: (CFDictionary) -> CTFontDescriptor = CTFontDescriptorCreateWithAttributes
    let _: (CTFontDescriptor, CFDictionary) -> CTFontDescriptor = CTFontDescriptorCreateCopyWithAttributes
    let _: (CTFontDescriptor, CFString) -> CTFontDescriptor? = CTFontDescriptorCreateCopyWithFamily
    let _: (CTFontDescriptor, CTFontSymbolicTraits, CTFontSymbolicTraits) -> CTFontDescriptor? = CTFontDescriptorCreateCopyWithSymbolicTraits
    let _: (CTFontDescriptor, CFSet?) -> CFArray? = CTFontDescriptorCreateMatchingFontDescriptors
    let _: (CTFontDescriptor, CFSet?) -> CTFontDescriptor? = CTFontDescriptorCreateMatchingFontDescriptor
    let _: (CTFontDescriptor) -> CFDictionary = CTFontDescriptorCopyAttributes
    let _: (CTFontDescriptor, CFString) -> CFTypeRef? = CTFontDescriptorCopyAttribute
    let _: () -> CFTypeID = CTFontDescriptorGetTypeID
    r.record("compiled", true)
}
