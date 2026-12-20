// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_inherited_keyboardDidShowNotification(_ r: Recorder) {
    r.record("UIResponder", UIResponder.keyboardDidShowNotification.rawValue)
    r.record("UIApplication", UIApplication.keyboardDidShowNotification.rawValue)
    r.record("UIView", UIView.keyboardDidShowNotification.rawValue)
}
