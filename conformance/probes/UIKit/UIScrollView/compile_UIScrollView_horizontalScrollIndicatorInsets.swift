// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_horizontalScrollIndicatorInsets(_ r: Recorder) {
    let _: (UIScrollView) -> UIEdgeInsets = { $0.horizontalScrollIndicatorInsets }
    let _: (UIScrollView, UIEdgeInsets) -> Void = { $0.horizontalScrollIndicatorInsets = $1 }
    r.record("compiled", true)
}
