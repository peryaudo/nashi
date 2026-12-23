// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_category_traits_read_back(_ r: Recorder) {
    let categories: [(String, UIContentSizeCategory)] = [
        ("unspecified", .unspecified),
        ("extraSmall", .extraSmall),
        ("large", .large),
        ("accessibilityExtraExtraExtraLarge", .accessibilityExtraExtraExtraLarge),
    ]
    for (label, category) in categories {
        r.record(label, UITraitCollection(preferredContentSizeCategory: category).preferredContentSizeCategory.rawValue)
    }
    r.record("unknown", UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(rawValue: "Nashi.Unknown.Category")).preferredContentSizeCategory.rawValue)
}
