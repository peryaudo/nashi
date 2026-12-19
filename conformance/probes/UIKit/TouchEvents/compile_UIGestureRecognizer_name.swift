// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_name(_ r: Recorder) {
    let _: (UIGestureRecognizer) -> String? = { object in object.name }
    let _: (UIGestureRecognizer, String?) -> Void = { object, value in object.name = value }
    r.record("compiled", true)
}
