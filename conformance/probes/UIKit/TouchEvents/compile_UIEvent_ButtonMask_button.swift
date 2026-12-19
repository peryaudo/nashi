// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIEvent_ButtonMask_button(_ r: Recorder) {
    let _: (Int) -> UIEvent.ButtonMask = { arg0 in UIEvent.ButtonMask.button(arg0) }
    r.record("compiled", true)
}
