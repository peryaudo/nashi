// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_value_unknown_style_fractions(_ r: Recorder) {
    let metrics = UIFontMetrics(forTextStyle: UIFont.TextStyle(rawValue: "Nashi.Unknown.Style"))
    let traits = UITraitCollection(preferredContentSizeCategory: .accessibilityExtraExtraExtraLarge)
    r.record("values", [0.1, 0.5, 10.5, 17.3, -17.3, 100.25].map { Double(metrics.scaledValue(for: CGFloat($0), compatibleWith: traits)) })
}
