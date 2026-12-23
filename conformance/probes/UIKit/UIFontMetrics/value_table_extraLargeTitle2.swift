// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_value_table_extraLargeTitle2(_ r: Recorder) {
    let categories: [(String, UIContentSizeCategory)] = [
        ("extraSmall", .extraSmall),
        ("small", .small),
        ("medium", .medium),
        ("large", .large),
        ("extraLarge", .extraLarge),
        ("extraExtraLarge", .extraExtraLarge),
        ("extraExtraExtraLarge", .extraExtraExtraLarge),
        ("accessibilityMedium", .accessibilityMedium),
        ("accessibilityLarge", .accessibilityLarge),
        ("accessibilityExtraLarge", .accessibilityExtraLarge),
        ("accessibilityExtraExtraLarge", .accessibilityExtraExtraLarge),
        ("accessibilityExtraExtraExtraLarge", .accessibilityExtraExtraExtraLarge),
    ]
    let metrics = UIFontMetrics(forTextStyle: .extraLargeTitle2)
    let inputs: [CGFloat] = [1000, 100, 17]
    for (label, category) in categories {
        let traits = UITraitCollection(preferredContentSizeCategory: category)
        r.record(label, inputs.map { Double(metrics.scaledValue(for: $0, compatibleWith: traits)) })
    }
}
