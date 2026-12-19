// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_type_UIEvent_ButtonMask(_ r: Recorder) {
    let _: UIEvent.ButtonMask.Type = UIEvent.ButtonMask.self
    r.record("compiled", true)
}
