// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_saffron_kettle_whistle(_ r: Recorder) {
    let metrics = UIFontMetrics(forTextStyle: .subheadline)
    let traits = UITraitCollection(preferredContentSizeCategory: .large)
    let inputs: [CGFloat] = [3.3, 29.9, -23.7, 0.2, 640.75]
    r.record("values", inputs.map { Double(metrics.scaledValue(for: $0, compatibleWith: traits)) })
}
