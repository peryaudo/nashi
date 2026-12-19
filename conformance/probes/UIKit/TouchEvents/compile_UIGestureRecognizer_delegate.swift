// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_delegate(_ r: Recorder) {
    let _: (UIGestureRecognizer) -> (any UIGestureRecognizerDelegate)? = { object in object.delegate }
    let _: (UIGestureRecognizer, (any UIGestureRecognizerDelegate)?) -> Void = { object, value in object.delegate = value }
    r.record("compiled", true)
}
