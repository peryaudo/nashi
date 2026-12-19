// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_ContentInsetAdjustmentBehavior_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UIScrollView.ContentInsetAdjustmentBehavior? = { UIScrollView.ContentInsetAdjustmentBehavior(rawValue: $0) }
    r.record("compiled", true)
}
