// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_value_unknown_style(_ r: Recorder) {
    let metrics = UIFontMetrics(forTextStyle: UIFont.TextStyle(rawValue: "Nashi.Unknown.Style"))
    let traits = UITraitCollection(preferredContentSizeCategory: .accessibilityExtraExtraExtraLarge)
    r.record("values", [17, 1000].map { Double(metrics.scaledValue(for: CGFloat($0), compatibleWith: traits)) })
}
