// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_copper_under_clouds(_ r: Recorder) {
    r.record("UIResponder", UIResponder.keyboardDidShowNotification.rawValue)
    r.record("UILabel", UILabel.keyboardDidShowNotification.rawValue)
    r.record("UITextField", UITextField.keyboardDidShowNotification.rawValue)
}
