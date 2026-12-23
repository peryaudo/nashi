// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_lantern_ferry_crossing(_ r: Recorder) {
    let traits: UITraitCollection = UITraitCollection(userInterfaceStyle: .light)
    let unknown = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(rawValue: ""))
    r.record("values", [23.7, 640].map { Double(UIFontMetrics(forTextStyle: .title3).scaledValue(for: CGFloat($0), compatibleWith: traits)) })
    r.record("empty", [23.7, 640].map { Double(UIFontMetrics(forTextStyle: .title3).scaledValue(for: CGFloat($0), compatibleWith: unknown)) })
}
