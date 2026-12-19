// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_state_setter(_ r: Recorder) {
    let _: (UIGestureRecognizer) -> Void = { object in object.state = .failed }
    r.record("compiled", true)
}
