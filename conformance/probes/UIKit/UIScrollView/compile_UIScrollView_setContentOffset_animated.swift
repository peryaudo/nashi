// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_setContentOffset_animated(_ r: Recorder) {
    let _: (UIScrollView, CGPoint, Bool) -> Void = { $0.setContentOffset($1, animated: $2) }
    r.record("compiled", true)
}
