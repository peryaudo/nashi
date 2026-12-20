// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private nonisolated func reference_compile_UIResponder_keyboardAnimationDurationUserInfoKey() -> String {
    UIResponder.keyboardAnimationDurationUserInfoKey
}

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIResponder_keyboardAnimationDurationUserInfoKey(_ r: Recorder) {
    _ = reference_compile_UIResponder_keyboardAnimationDurationUserInfoKey
    r.record("compiles", true)
}
