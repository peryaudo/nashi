// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_preferred_descriptor_size_negative_infinity(_ r: Recorder) {
    let original = UIFont.preferredFont(forTextStyle: .headline)
    let font = UIFont(descriptor: original.fontDescriptor, size: -CGFloat.infinity)
    func metric(_ value: CGFloat) -> Any {
        if value.isNaN { return "nan" }
        if value == .infinity { return "infinity" }
        if value == -.infinity { return "-infinity" }
        return Double(value)
    }
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight, font.leading, font.capHeight, font.xHeight].map(metric))
}
