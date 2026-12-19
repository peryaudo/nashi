// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_verticalScrollIndicatorInsets(_ r: Recorder) {
    let _: (UIScrollView) -> UIEdgeInsets = { $0.verticalScrollIndicatorInsets }
    let _: (UIScrollView, UIEdgeInsets) -> Void = { $0.verticalScrollIndicatorInsets = $1 }
    r.record("compiled", true)
}
