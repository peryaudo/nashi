// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_symbolic_set_operations(_ r: Recorder) {
    let mixed: UIFontDescriptor.SymbolicTraits = [.traitBold, .traitCondensed, .classSansSerif]
    r.record("raw", mixed.rawValue)
    r.record("containsBold", mixed.contains(.traitBold))
    r.record("containsItalic", mixed.contains(.traitItalic))
    let familyClass: UIFontDescriptor.Class = Int(mixed.intersection(.classMask).rawValue)
    r.record("class", familyClass)
    r.record("withoutClass", mixed.subtracting(.classMask).rawValue)
    r.record("unknownBitKept", UIFontDescriptor.SymbolicTraits(rawValue: 1 << 20).rawValue)
    r.record("empty", UIFontDescriptor.SymbolicTraits(rawValue: 0).isEmpty)
}
