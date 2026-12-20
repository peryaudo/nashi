// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_inherited_keyboardDidChangeFrameNotification(_ r: Recorder) {
    r.record("UIResponder", UIResponder.keyboardDidChangeFrameNotification.rawValue)
    r.record("UIApplication", UIApplication.keyboardDidChangeFrameNotification.rawValue)
    r.record("UIView", UIView.keyboardDidChangeFrameNotification.rawValue)
}
