// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_delaysTouchesEnded(_ r: Recorder) {
    let _: (UIGestureRecognizer) -> Bool = { object in object.delaysTouchesEnded }
    let _: (UIGestureRecognizer, Bool) -> Void = { object, value in object.delaysTouchesEnded = value }
    r.record("compiled", true)
}
