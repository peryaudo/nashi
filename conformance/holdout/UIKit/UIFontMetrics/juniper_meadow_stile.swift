// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_juniper_meadow_stile(_ r: Recorder) {
    let metrics = UIFontMetrics(forTextStyle: .callout)
    let traits = UITraitCollection(preferredContentSizeCategory: .accessibilityExtraLarge)
    let inputs: [CGFloat] = [3, 29, 250, 640.75, -23.7, 0, 0.2]
    r.record("values", inputs.map { Double(metrics.scaledValue(for: $0, compatibleWith: traits)) })
}
