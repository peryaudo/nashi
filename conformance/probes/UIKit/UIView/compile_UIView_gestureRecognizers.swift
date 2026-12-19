// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_gestureRecognizers(_ r: Recorder) {
    let _: (UIView) -> [UIGestureRecognizer]? = { $0.gestureRecognizers }
    let _: (UIView, [UIGestureRecognizer]?) -> Void = { $0.gestureRecognizers = $1 }
    r.record("compiled", true)
}
