// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_value_fractions_scaled(_ r: Recorder) {
    let metrics = UIFontMetrics(forTextStyle: .body)
    let inputs: [CGFloat] = [0.1, 0.5, 1, 10.5, 17.3, 100.25]
    let categories: [(String, UIContentSizeCategory)] = [
        ("extraLarge", .extraLarge),
        ("accessibilityLarge", .accessibilityLarge),
    ]
    for (label, category) in categories {
        let traits = UITraitCollection(preferredContentSizeCategory: category)
        r.record(label, inputs.map { Double(metrics.scaledValue(for: $0, compatibleWith: traits)) })
    }
}
