// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_type_UITextField_DidEndEditingReason(_ r: Recorder) {
    let _: UITextField.DidEndEditingReason.Type = UITextField.DidEndEditingReason.self
    r.record("compiled", true)
}
