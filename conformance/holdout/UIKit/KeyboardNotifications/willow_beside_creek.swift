// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_willow_beside_creek(_ r: Recorder) {
    r.record("UIResponder", UIResponder.keyboardDidHideNotification.rawValue)
    r.record("UILabel", UILabel.keyboardDidHideNotification.rawValue)
    r.record("UITextField", UITextField.keyboardDidHideNotification.rawValue)
}
