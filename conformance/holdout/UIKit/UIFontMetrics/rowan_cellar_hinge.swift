// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_rowan_cellar_hinge(_ r: Recorder) {
    func metricsOf(_ font: UIFont) -> [Double] {
        [font.pointSize, font.ascender, font.descender, font.lineHeight, font.leading, font.capHeight, font.xHeight].map { Double($0) }
    }
    let base = UIFont.systemFont(ofSize: 23)
    let scaled = UIFontMetrics(forTextStyle: .footnote).scaledFont(for: base, compatibleWith: UITraitCollection(preferredContentSizeCategory: .extraSmall))
    r.record("metrics", metricsOf(scaled))
    r.record("isBold", scaled.fontDescriptor.symbolicTraits.contains(.traitBold))
    let same = UIFont.systemFont(ofSize: scaled.pointSize)
    r.record("equalsFactory", scaled == same)
}
