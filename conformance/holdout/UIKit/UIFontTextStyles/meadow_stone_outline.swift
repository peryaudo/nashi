// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_meadow_stone_outline(_ r: Recorder) {
    let original = UIFont.preferredFont(forTextStyle: .subheadline)
    guard let descriptor = original.fontDescriptor.withSymbolicTraits(.traitBold) else {
        r.record("available", false)
        return
    }
    r.record("available", true)
    let font = UIFont(descriptor: descriptor, size: original.pointSize)
    r.record("bold", font.fontDescriptor.symbolicTraits.contains(.traitBold))
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight].map { Double($0) })
}
