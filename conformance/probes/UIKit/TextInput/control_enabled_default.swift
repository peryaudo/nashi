// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_control_enabled_default(_ r: Recorder) {
    let control = UIControl(frame: .zero)
    r.record("default", control.isEnabled)
}
