// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_ParagraphStyles_compile_deprecated_members(_ r: Recorder) {
    let _: CTTextAlignment = CTTextAlignment.kCTLeftTextAlignment
    let _: CTTextAlignment = CTTextAlignment.kCTRightTextAlignment
    let _: CTTextAlignment = CTTextAlignment.kCTCenterTextAlignment
    let _: CTTextAlignment = CTTextAlignment.kCTJustifiedTextAlignment
    let _: CTTextAlignment = CTTextAlignment.kCTNaturalTextAlignment
    let _: CTParagraphStyleSpecifier = CTParagraphStyleSpecifier.lineSpacing
    r.record("compiled", true)
}
