// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_default_values(_ r: Recorder) {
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
    for (label, category) in categories {
        let traits = UITraitCollection(preferredContentSizeCategory: category)
        r.record(label, [17, 1000].map { Double(UIFontMetrics.default.scaledValue(for: CGFloat($0), compatibleWith: traits)) })
    }
}
