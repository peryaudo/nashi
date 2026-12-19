// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_State_began(_ r: Recorder) {
    let _: () -> UIGestureRecognizer.State = { UIGestureRecognizer.State.began }
    r.record("compiled", true)
}
