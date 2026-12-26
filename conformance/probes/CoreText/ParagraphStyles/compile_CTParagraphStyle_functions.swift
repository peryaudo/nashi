// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_ParagraphStyles_compile_CTParagraphStyle_functions(_ r: Recorder) {
    let _: CFString = kCTParagraphStyleAttributeName
    let _: (CTParagraphStyle, CTParagraphStyle) -> Bool = { $0 == $1 }
    let _: (CTParagraphStyle, inout Hasher) -> Void = { $0.hash(into: &$1) }
    let _: (CTParagraphStyle) -> Int = { $0.hashValue }
    let _: (UnsafePointer<CTParagraphStyleSetting>?, Int) -> CTParagraphStyle = CTParagraphStyleCreate
    let _: (CTParagraphStyle) -> CTParagraphStyle = CTParagraphStyleCreateCopy
    let _: (CTParagraphStyle, CTParagraphStyleSpecifier, Int, UnsafeMutableRawPointer) -> Bool = CTParagraphStyleGetValueForSpecifier
    let _: () -> CFTypeID = CTParagraphStyleGetTypeID

    r.record("compiled", true)
}
