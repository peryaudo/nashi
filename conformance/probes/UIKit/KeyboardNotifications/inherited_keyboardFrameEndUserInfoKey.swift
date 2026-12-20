// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_inherited_keyboardFrameEndUserInfoKey(_ r: Recorder) {
    r.record("UIResponder", UIResponder.keyboardFrameEndUserInfoKey)
    r.record("UIApplication", UIApplication.keyboardFrameEndUserInfoKey)
    r.record("UIView", UIView.keyboardFrameEndUserInfoKey)
}
