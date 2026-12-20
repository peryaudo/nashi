// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_inherited_keyboardDidHideNotification(_ r: Recorder) {
    r.record("UIResponder", UIResponder.keyboardDidHideNotification.rawValue)
    r.record("UIApplication", UIApplication.keyboardDidHideNotification.rawValue)
    r.record("UIView", UIView.keyboardDidHideNotification.rawValue)
}
