// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_cancelsTouchesInView(_ r: Recorder) {
    let _: (UIGestureRecognizer) -> Bool = { object in object.cancelsTouchesInView }
    let _: (UIGestureRecognizer, Bool) -> Void = { object, value in object.cancelsTouchesInView = value }
    r.record("compiled", true)
}
