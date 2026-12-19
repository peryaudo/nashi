// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_DecelerationRate_normal(_ r: Recorder) {
    let _: UIScrollView.DecelerationRate = UIScrollView.DecelerationRate.normal
    r.record("compiled", true)
}
