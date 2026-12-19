// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_DecelerationRate_init_rawValue(_ r: Recorder) {
    let _: (CGFloat) -> UIScrollView.DecelerationRate = { UIScrollView.DecelerationRate(rawValue: $0) }
    r.record("compiled", true)
}
