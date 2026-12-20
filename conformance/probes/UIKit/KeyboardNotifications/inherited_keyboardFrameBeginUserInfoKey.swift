// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_inherited_keyboardFrameBeginUserInfoKey(_ r: Recorder) {
    r.record("UIResponder", UIResponder.keyboardFrameBeginUserInfoKey)
    r.record("UIApplication", UIApplication.keyboardFrameBeginUserInfoKey)
    r.record("UIView", UIView.keyboardFrameBeginUserInfoKey)
}
