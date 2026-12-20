// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private nonisolated func reference_compile_UIResponder_keyboardDidChangeFrameNotification() -> NSNotification.Name {
    UIResponder.keyboardDidChangeFrameNotification
}

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIResponder_keyboardDidChangeFrameNotification(_ r: Recorder) {
    _ = reference_compile_UIResponder_keyboardDidChangeFrameNotification
    r.record("compiles", true)
}
