// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_raw_keyboardAnimationDurationUserInfoKey(_ r: Recorder) {
    r.record("value", UIResponder.keyboardAnimationDurationUserInfoKey)
}
