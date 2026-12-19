// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_require_toFail(_ r: Recorder) {
    let _: (UIGestureRecognizer, UIGestureRecognizer) -> Void = { object, arg0 in object.require(toFail: arg0) }
    r.record("compiled", true)
}
