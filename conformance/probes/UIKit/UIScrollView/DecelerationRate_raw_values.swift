// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_DecelerationRate_raw_values(_ r: Recorder) {
    r.record("bits", [UIScrollView.DecelerationRate.normal.rawValue, UIScrollView.DecelerationRate.fast.rawValue].map { String(Double($0).bitPattern) })
    r.record("custom", Double(UIScrollView.DecelerationRate(rawValue: 0.42).rawValue))
}
