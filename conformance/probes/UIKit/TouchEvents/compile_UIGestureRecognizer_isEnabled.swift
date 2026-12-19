// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_isEnabled(_ r: Recorder) {
    let _: (UIGestureRecognizer) -> Bool = { object in object.isEnabled }
    let _: (UIGestureRecognizer, Bool) -> Void = { object, value in object.isEnabled = value }
    r.record("compiled", true)
}
