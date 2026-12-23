// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_preferred_font_base(_ r: Recorder) {
    func metricsOf(_ font: UIFont) -> [Double] {
        [font.pointSize, font.ascender, font.descender, font.lineHeight, font.leading, font.capHeight, font.xHeight].map { Double($0) }
    }
    let base = UIFont.preferredFont(forTextStyle: .body)
    r.record("base", metricsOf(base))
    let scaled = UIFontMetrics(forTextStyle: .body).scaledFont(for: base, compatibleWith: UITraitCollection(preferredContentSizeCategory: .accessibilityLarge))
    r.record("metrics", metricsOf(scaled))
}
