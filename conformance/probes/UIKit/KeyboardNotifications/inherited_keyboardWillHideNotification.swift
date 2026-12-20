// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_inherited_keyboardWillHideNotification(_ r: Recorder) {
    r.record("UIResponder", UIResponder.keyboardWillHideNotification.rawValue)
    r.record("UIApplication", UIApplication.keyboardWillHideNotification.rawValue)
    r.record("UIView", UIView.keyboardWillHideNotification.rawValue)
}
