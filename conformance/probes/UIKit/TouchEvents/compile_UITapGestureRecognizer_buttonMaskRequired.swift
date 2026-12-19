// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITapGestureRecognizer_buttonMaskRequired(_ r: Recorder) {
    let _: (UITapGestureRecognizer) -> UIEvent.ButtonMask = { object in object.buttonMaskRequired }
    let _: (UITapGestureRecognizer, UIEvent.ButtonMask) -> Void = { object, value in object.buttonMaskRequired = value }
    r.record("compiled", true)
}
