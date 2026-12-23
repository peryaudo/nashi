// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_value_unknown_category(_ r: Recorder) {
    let metrics = UIFontMetrics(forTextStyle: .body)
    let traits: UITraitCollection? = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(rawValue: "Nashi.Unknown.Category"))
    let inputs: [CGFloat] = [0.1, 17.3, -17.3, 1000]
    r.record("values", inputs.map { Double(metrics.scaledValue(for: $0, compatibleWith: traits)) })
}
