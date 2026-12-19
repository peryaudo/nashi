// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_ContentInsetAdjustmentBehavior_rawValue(_ r: Recorder) {
    let _: (UIScrollView.ContentInsetAdjustmentBehavior) -> Int = { $0.rawValue }
    r.record("compiled", true)
}
