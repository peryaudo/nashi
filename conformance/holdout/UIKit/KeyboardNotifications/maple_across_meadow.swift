// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_maple_across_meadow(_ r: Recorder) {
    r.record("UIResponder", UIResponder.keyboardFrameBeginUserInfoKey)
    r.record("UILabel", UILabel.keyboardFrameBeginUserInfoKey)
    r.record("UITextField", UITextField.keyboardFrameBeginUserInfoKey)
}
