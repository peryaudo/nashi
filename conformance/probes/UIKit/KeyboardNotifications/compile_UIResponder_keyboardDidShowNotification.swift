// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private nonisolated func reference_compile_UIResponder_keyboardDidShowNotification() -> NSNotification.Name {
    UIResponder.keyboardDidShowNotification
}

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIResponder_keyboardDidShowNotification(_ r: Recorder) {
    _ = reference_compile_UIResponder_keyboardDidShowNotification
    r.record("compiles", true)
}
