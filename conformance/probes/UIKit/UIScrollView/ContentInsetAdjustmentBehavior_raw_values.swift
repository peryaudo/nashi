// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_ContentInsetAdjustmentBehavior_raw_values(_ r: Recorder) {
    let values = [UIScrollView.ContentInsetAdjustmentBehavior.automatic, UIScrollView.ContentInsetAdjustmentBehavior.scrollableAxes, UIScrollView.ContentInsetAdjustmentBehavior.never, UIScrollView.ContentInsetAdjustmentBehavior.always].map { $0.rawValue }
    r.record("values", values)
    r.record("outside", [-1, (values.max() ?? 0) + 1].map { UIScrollView.ContentInsetAdjustmentBehavior(rawValue: $0)?.rawValue ?? Int.min })
}
