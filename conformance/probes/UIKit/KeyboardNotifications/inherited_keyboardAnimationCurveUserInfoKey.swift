// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_inherited_keyboardAnimationCurveUserInfoKey(_ r: Recorder) {
    r.record("UIResponder", UIResponder.keyboardAnimationCurveUserInfoKey)
    r.record("UIApplication", UIApplication.keyboardAnimationCurveUserInfoKey)
    r.record("UIView", UIView.keyboardAnimationCurveUserInfoKey)
}
