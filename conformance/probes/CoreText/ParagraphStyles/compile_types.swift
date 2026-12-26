// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_ParagraphStyles_compile_types(_ r: Recorder) {
    let _: CTParagraphStyle.Type = CTParagraphStyle.self
    let _: CTParagraphStyleSetting.Type = CTParagraphStyleSetting.self
    let _: CTTextAlignment.Type = CTTextAlignment.self
    let _: CTLineBreakMode.Type = CTLineBreakMode.self
    let _: CTWritingDirection.Type = CTWritingDirection.self
    let _: CTParagraphStyleSpecifier.Type = CTParagraphStyleSpecifier.self
    let _: CTTextTab.Type = CTTextTab.self
    r.record("compiled", true)
}
