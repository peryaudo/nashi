// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_value_zero_negative_scaled(_ r: Recorder) {
    let metrics = UIFontMetrics(forTextStyle: .body)
    let traits = UITraitCollection(preferredContentSizeCategory: .extraExtraExtraLarge)
    let inputs: [CGFloat] = [0, 17.3, -17.3, 0.1, -0.1, 1000, -1000]
    r.record("values", inputs.map { Double(metrics.scaledValue(for: $0, compatibleWith: traits)) })
}
