// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizerDelegate_gestureRecognizerShouldBegin(_ r: Recorder) {
    let _: (any UIGestureRecognizerDelegate, UIGestureRecognizer) -> Bool? = { object, arg0 in object.gestureRecognizerShouldBegin?(arg0) }
    r.record("compiled", true)
}
