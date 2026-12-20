// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_style_traits_extraLargeTitle2_remove_bold(_ r: Recorder) {
    let original = UIFont.preferredFont(forTextStyle: .extraLargeTitle2)
    let originalDescriptor = original.fontDescriptor
    let originalTraits = originalDescriptor.symbolicTraits
    r.record("originalTraits", originalTraits.rawValue)
    r.record("originalBold", originalTraits.contains(.traitBold))
    r.record("originalItalic", originalTraits.contains(.traitItalic))
    let requested: UIFontDescriptor.SymbolicTraits = originalTraits.subtracting(.traitBold)
    guard let descriptor = originalDescriptor.withSymbolicTraits(requested) else {
        r.record("available", false)
        return
    }
    r.record("available", true)
    r.record("descriptorTraits", descriptor.symbolicTraits.rawValue)
    let font = UIFont(descriptor: descriptor, size: 0)
    let resultTraits = font.fontDescriptor.symbolicTraits
    r.record("resultTraits", resultTraits.rawValue)
    r.record("resultBold", resultTraits.contains(.traitBold))
    r.record("resultItalic", resultTraits.contains(.traitItalic))
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight,
                         font.leading, font.capHeight, font.xHeight].map { Double($0) })
}
