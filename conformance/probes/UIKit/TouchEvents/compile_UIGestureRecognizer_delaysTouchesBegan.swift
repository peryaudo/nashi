// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_delaysTouchesBegan(_ r: Recorder) {
    let _: (UIGestureRecognizer) -> Bool = { object in object.delaysTouchesBegan }
    let _: (UIGestureRecognizer, Bool) -> Void = { object, value in object.delaysTouchesBegan = value }
    r.record("compiled", true)
}
