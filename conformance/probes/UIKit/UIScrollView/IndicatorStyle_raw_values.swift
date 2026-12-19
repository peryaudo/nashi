// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_IndicatorStyle_raw_values(_ r: Recorder) {
    let values = [UIScrollView.IndicatorStyle.default, UIScrollView.IndicatorStyle.black, UIScrollView.IndicatorStyle.white].map { $0.rawValue }
    r.record("values", values)
    r.record("outside", [-1, (values.max() ?? 0) + 1].map { UIScrollView.IndicatorStyle(rawValue: $0)?.rawValue ?? Int.min })
}
