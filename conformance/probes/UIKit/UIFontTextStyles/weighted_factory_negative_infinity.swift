// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_weighted_factory_negative_infinity(_ r: Recorder) {
    let font = UIFont.systemFont(ofSize: -CGFloat.infinity, weight: .semibold)
    func metric(_ value: CGFloat) -> Any {
        if value.isNaN { return "nan" }
        if value == .infinity { return "infinity" }
        if value == -.infinity { return "-infinity" }
        return Double(value)
    }
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight, font.leading, font.capHeight, font.xHeight].map(metric))
}
