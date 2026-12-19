// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_numberOfTouches(_ r: Recorder) {
    let _: (UIGestureRecognizer) -> Int = { object in object.numberOfTouches }
    r.record("compiled", true)
}
