// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizerDelegate_shouldReceive_touch(_ r: Recorder) {
    let _: (any UIGestureRecognizerDelegate, UIGestureRecognizer, UITouch) -> Bool? = { object, arg0, arg1 in object.gestureRecognizer?(arg0, shouldReceive: arg1) }
    r.record("compiled", true)
}
