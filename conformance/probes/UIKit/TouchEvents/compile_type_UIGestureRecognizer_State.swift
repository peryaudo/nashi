// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_type_UIGestureRecognizer_State(_ r: Recorder) {
    let _: UIGestureRecognizer.State.Type = UIGestureRecognizer.State.self
    r.record("compiled", true)
}
