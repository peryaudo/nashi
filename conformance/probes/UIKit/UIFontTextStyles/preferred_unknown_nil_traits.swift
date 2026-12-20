// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_preferred_unknown_nil_traits(_ r: Recorder) {
    let style = UIFont.TextStyle(rawValue: "Nashi.Unknown.Style")
    let font = UIFont.preferredFont(forTextStyle: style, compatibleWith: nil)
    func metric(_ value: CGFloat) -> Any {
        if value.isNaN { return "nan" }
        if value == .infinity { return "infinity" }
        if value == -.infinity { return "-infinity" }
        return Double(value)
    }
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight, font.leading, font.capHeight, font.xHeight].map(metric))
    r.record("equalsBody", font == UIFont.preferredFont(forTextStyle: .body))
}
