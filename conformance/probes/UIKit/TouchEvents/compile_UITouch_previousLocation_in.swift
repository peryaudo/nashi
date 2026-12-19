// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITouch_previousLocation_in(_ r: Recorder) {
    let _: (UITouch, UIView?) -> CGPoint = { object, arg0 in object.previousLocation(in: arg0) }
    r.record("compiled", true)
}
