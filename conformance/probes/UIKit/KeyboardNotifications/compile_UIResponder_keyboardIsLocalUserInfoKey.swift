// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private nonisolated func reference_compile_UIResponder_keyboardIsLocalUserInfoKey() -> String {
    UIResponder.keyboardIsLocalUserInfoKey
}

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIResponder_keyboardIsLocalUserInfoKey(_ r: Recorder) {
    _ = reference_compile_UIResponder_keyboardIsLocalUserInfoKey
    r.record("compiles", true)
}
