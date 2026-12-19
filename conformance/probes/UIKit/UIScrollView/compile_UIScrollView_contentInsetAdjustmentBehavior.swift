// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_contentInsetAdjustmentBehavior(_ r: Recorder) {
    let _: (UIScrollView) -> UIScrollView.ContentInsetAdjustmentBehavior = { $0.contentInsetAdjustmentBehavior }
    let _: (UIScrollView, UIScrollView.ContentInsetAdjustmentBehavior) -> Void = { $0.contentInsetAdjustmentBehavior = $1 }
    r.record("compiled", true)
}
