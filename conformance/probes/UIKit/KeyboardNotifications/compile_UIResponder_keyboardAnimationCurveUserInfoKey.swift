// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private nonisolated func reference_compile_UIResponder_keyboardAnimationCurveUserInfoKey() -> String {
    UIResponder.keyboardAnimationCurveUserInfoKey
}

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIResponder_keyboardAnimationCurveUserInfoKey(_ r: Recorder) {
    _ = reference_compile_UIResponder_keyboardAnimationCurveUserInfoKey
    r.record("compiles", true)
}
