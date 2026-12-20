// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private nonisolated func reference_compile_UIResponder_keyboardFrameBeginUserInfoKey() -> String {
    UIResponder.keyboardFrameBeginUserInfoKey
}

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIResponder_keyboardFrameBeginUserInfoKey(_ r: Recorder) {
    _ = reference_compile_UIResponder_keyboardFrameBeginUserInfoKey
    r.record("compiles", true)
}
