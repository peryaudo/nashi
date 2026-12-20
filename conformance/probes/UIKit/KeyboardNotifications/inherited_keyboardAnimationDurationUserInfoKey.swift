// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_inherited_keyboardAnimationDurationUserInfoKey(_ r: Recorder) {
    r.record("UIResponder", UIResponder.keyboardAnimationDurationUserInfoKey)
    r.record("UIApplication", UIApplication.keyboardAnimationDurationUserInfoKey)
    r.record("UIView", UIView.keyboardAnimationDurationUserInfoKey)
}
