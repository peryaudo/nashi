// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_style_metrics_values(_ r: Recorder) {
    let styles: [(String, UIFont.TextStyle)] = [
        ("largeTitle", .largeTitle),
        ("title1", .title1),
        ("title2", .title2),
        ("title3", .title3),
        ("headline", .headline),
        ("subheadline", .subheadline),
        ("body", .body),
        ("callout", .callout),
        ("footnote", .footnote),
        ("caption1", .caption1),
        ("caption2", .caption2),
        ("extraLargeTitle", .extraLargeTitle),
        ("extraLargeTitle2", .extraLargeTitle2),
    ]
    let traits = UITraitCollection(preferredContentSizeCategory: .accessibilityLarge)
    for (label, style) in styles {
        r.record(label, Double(style.metrics.scaledValue(for: 1000, compatibleWith: traits)))
    }
}
