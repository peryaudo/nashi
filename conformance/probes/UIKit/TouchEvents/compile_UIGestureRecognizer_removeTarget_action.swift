// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_removeTarget_action(_ r: Recorder) {
    let _: (UIGestureRecognizer, Any?, Selector?) -> Void = { object, arg0, arg1 in object.removeTarget(arg0, action: arg1) }
    r.record("compiled", true)
}
