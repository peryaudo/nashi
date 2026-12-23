// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_marble_stair_landing(_ r: Recorder) {
    let styles: [(String, UIFont.TextStyle)] = [
        ("callout", .callout),
        ("title3", .title3),
        ("footnote", .footnote),
    ]
    let inputs: [CGFloat] = [3.3, -23.7, 640.75]
    for (label, style) in styles {
        r.record(label, inputs.map { Double(style.metrics.scaledValue(for: $0)) })
        r.record(label + "Nil", inputs.map { Double(style.metrics.scaledValue(for: $0, compatibleWith: nil)) })
    }
}
