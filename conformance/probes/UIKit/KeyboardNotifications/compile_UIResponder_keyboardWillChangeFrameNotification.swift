// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private nonisolated func reference_compile_UIResponder_keyboardWillChangeFrameNotification() -> NSNotification.Name {
    UIResponder.keyboardWillChangeFrameNotification
}

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIResponder_keyboardWillChangeFrameNotification(_ r: Recorder) {
    _ = reference_compile_UIResponder_keyboardWillChangeFrameNotification
    r.record("compiles", true)
}
