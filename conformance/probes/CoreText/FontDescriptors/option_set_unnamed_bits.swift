// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontDescriptors_option_set_unnamed_bits(_ r: Recorder) {
    let traits = CTFontSymbolicTraits(rawValue: 1 << 9)
    r.record("traitsKept", traits.rawValue)
    r.record("traitsUnion", traits.union(.traitBold).rawValue)
    r.record("traitsContainsBold", traits.contains(.traitBold))
    let literal: CTFontSymbolicTraits = [.traitBold, .traitItalic]
    r.record("literal", literal.rawValue)
    r.record("intersection", literal.intersection(.traitBold).rawValue)
    r.record("classKept", CTFontStylisticClass(rawValue: 1 << 3).rawValue)
    r.record("tableOptionsKept", CTFontTableOptions(rawValue: 1 << 7).rawValue)
    r.record("tableOptionsEmpty", CTFontTableOptions().rawValue)
}
