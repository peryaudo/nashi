// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_inherited_keyboardWillShowNotification(_ r: Recorder) {
    r.record("UIResponder", UIResponder.keyboardWillShowNotification.rawValue)
    r.record("UIApplication", UIApplication.keyboardWillShowNotification.rawValue)
    r.record("UIView", UIView.keyboardWillShowNotification.rawValue)
}
