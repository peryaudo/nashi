// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_value_without_traits(_ r: Recorder) {
    let styles: [(String, UIFont.TextStyle)] = [
        ("body", .body),
        ("headline", .headline),
        ("caption2", .caption2),
        ("largeTitle", .largeTitle),
    ]
    let inputs: [CGFloat] = [0.1, 17.3, -17.3, 1000]
    let large = UITraitCollection(preferredContentSizeCategory: .large)
    for (label, style) in styles {
        let metrics = UIFontMetrics(forTextStyle: style)
        r.record(label, inputs.map { Double(metrics.scaledValue(for: $0)) })
        r.record(label + "Large", inputs.map { Double(metrics.scaledValue(for: $0, compatibleWith: large)) })
    }
}
