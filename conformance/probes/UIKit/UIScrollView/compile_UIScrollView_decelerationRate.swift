// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_decelerationRate(_ r: Recorder) {
    let _: (UIScrollView) -> UIScrollView.DecelerationRate = { $0.decelerationRate }
    let _: (UIScrollView, UIScrollView.DecelerationRate) -> Void = { $0.decelerationRate = $1 }
    r.record("compiled", true)
}
