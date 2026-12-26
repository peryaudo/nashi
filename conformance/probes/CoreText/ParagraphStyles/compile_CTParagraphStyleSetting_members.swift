// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_ParagraphStyles_compile_CTParagraphStyleSetting_members(_ r: Recorder) {
    let _: (CTParagraphStyleSpecifier, Int, UnsafeRawPointer) -> CTParagraphStyleSetting = CTParagraphStyleSetting.init(spec:valueSize:value:)
    let _: WritableKeyPath<CTParagraphStyleSetting, CTParagraphStyleSpecifier> = \CTParagraphStyleSetting.spec
    let _: WritableKeyPath<CTParagraphStyleSetting, Int> = \CTParagraphStyleSetting.valueSize
    let _: WritableKeyPath<CTParagraphStyleSetting, UnsafeRawPointer> = \CTParagraphStyleSetting.value

    r.record("compiled", true)
}
