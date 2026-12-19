// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_ContentInsetAdjustmentBehavior_scrollableAxes(_ r: Recorder) {
    let _: UIScrollView.ContentInsetAdjustmentBehavior = UIScrollView.ContentInsetAdjustmentBehavior.scrollableAxes
    r.record("compiled", true)
}
