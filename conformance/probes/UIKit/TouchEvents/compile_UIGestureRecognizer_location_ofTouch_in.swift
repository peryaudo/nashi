// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_location_ofTouch_in(_ r: Recorder) {
    let _: (UIGestureRecognizer, Int, UIView?) -> CGPoint = { object, arg0, arg1 in object.location(ofTouch: arg0, in: arg1) }
    r.record("compiled", true)
}
