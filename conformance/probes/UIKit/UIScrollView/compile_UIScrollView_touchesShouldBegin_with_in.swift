// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_touchesShouldBegin_with_in(_ r: Recorder) {
    let _: (UIScrollView, Set<UITouch>, UIEvent?, UIView) -> Bool = { $0.touchesShouldBegin($1, with: $2, in: $3) }
    r.record("compiled", true)
}
