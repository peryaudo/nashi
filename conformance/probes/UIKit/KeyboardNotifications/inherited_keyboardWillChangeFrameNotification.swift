// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_inherited_keyboardWillChangeFrameNotification(_ r: Recorder) {
    r.record("UIResponder", UIResponder.keyboardWillChangeFrameNotification.rawValue)
    r.record("UIApplication", UIApplication.keyboardWillChangeFrameNotification.rawValue)
    r.record("UIView", UIView.keyboardWillChangeFrameNotification.rawValue)
}
