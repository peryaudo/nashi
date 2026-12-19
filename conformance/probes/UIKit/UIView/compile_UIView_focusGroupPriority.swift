// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_focusGroupPriority(_ r: Recorder) {
    let _: (UIView) -> UIFocusGroupPriority = { $0.focusGroupPriority }
    let _: (UIView, UIFocusGroupPriority) -> Void = { $0.focusGroupPriority = $1 }
    r.record("compiled", true)
}
