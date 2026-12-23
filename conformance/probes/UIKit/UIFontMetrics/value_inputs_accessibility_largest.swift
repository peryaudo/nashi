// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_value_inputs_accessibility_largest(_ r: Recorder) {
    let metrics = UIFontMetrics(forTextStyle: .body)
    let traits = UITraitCollection(preferredContentSizeCategory: .accessibilityExtraExtraExtraLarge)
    let inputs: [CGFloat] = [1, 2, 17, 100, 1000, 12345]
    r.record("values", inputs.map { Double(metrics.scaledValue(for: $0, compatibleWith: traits)) })
}
