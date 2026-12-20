// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_control_enabled_assignment(_ r: Recorder) {
    let control = UIControl(frame: .zero)
    control.isEnabled = false
    r.record("disabled", control.isEnabled)
    control.isEnabled = true
    r.record("reenabled", control.isEnabled)
}
