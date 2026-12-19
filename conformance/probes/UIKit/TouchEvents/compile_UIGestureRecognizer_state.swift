// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_state(_ r: Recorder) {
    let _: (UIGestureRecognizer) -> UIGestureRecognizer.State = { object in object.state }
    r.record("compiled", true)
}
