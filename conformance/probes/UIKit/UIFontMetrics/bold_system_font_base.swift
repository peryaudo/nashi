// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_bold_system_font_base(_ r: Recorder) {
    func metricsOf(_ font: UIFont) -> [Double] {
        [font.pointSize, font.ascender, font.descender, font.lineHeight, font.leading, font.capHeight, font.xHeight].map { Double($0) }
    }
    let base = UIFont.boldSystemFont(ofSize: 17)
    let scaled = UIFontMetrics(forTextStyle: .headline).scaledFont(for: base, compatibleWith: UITraitCollection(preferredContentSizeCategory: .accessibilityMedium))
    r.record("metrics", metricsOf(scaled))
    r.record("isBold", scaled.fontDescriptor.symbolicTraits.contains(.traitBold))
    let same = UIFont.boldSystemFont(ofSize: scaled.pointSize)
    r.record("equalsFactory", scaled == same)
}
