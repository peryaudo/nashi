// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private nonisolated func reference_compile_UIResponder_keyboardDidHideNotification() -> NSNotification.Name {
    UIResponder.keyboardDidHideNotification
}

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIResponder_keyboardDidHideNotification(_ r: Recorder) {
    _ = reference_compile_UIResponder_keyboardDidHideNotification
    r.record("compiles", true)
}
