// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_isTracking(_ r: Recorder) {
    let _: (UIScrollView) -> Bool = { $0.isTracking }
    r.record("compiled", true)
}
