// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIControl_init_frame(_ r: Recorder) {
    let _: (CGRect) -> UIControl = { UIControl(frame: $0) }
    r.record("compiled", true)
}
