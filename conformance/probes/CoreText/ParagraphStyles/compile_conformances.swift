// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_ParagraphStyles_compile_conformances(_ r: Recorder) {
    func object<T: Equatable & Hashable>(_: T.Type) {}
    func value<T: BitwiseCopyable & Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}
    func bits<T: BitwiseCopyable>(_: T.Type) {}
    object(CTParagraphStyle.self)
    object(CTTextTab.self)
    bits(CTParagraphStyleSetting.self)
    value(CTTextAlignment.self)
    value(CTLineBreakMode.self)
    value(CTWritingDirection.self)
    value(CTParagraphStyleSpecifier.self)

    r.record("compiled", true)
}
