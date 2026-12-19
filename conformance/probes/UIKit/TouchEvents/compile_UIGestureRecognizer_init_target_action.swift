// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_init_target_action(_ r: Recorder) {
    let _: (Any?, Selector?) -> UIGestureRecognizer = { arg0, arg1 in UIGestureRecognizer(target: arg0, action: arg1) }
    r.record("compiled", true)
}
