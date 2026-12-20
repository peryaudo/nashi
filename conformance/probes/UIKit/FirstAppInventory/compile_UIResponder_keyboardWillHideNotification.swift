// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

private nonisolated func reference_compile_UIResponder_keyboardWillHideNotification() -> NSNotification.Name {
    UIResponder.keyboardWillHideNotification
}

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIResponder_keyboardWillHideNotification(_ r: Recorder) {
    _ = reference_compile_UIResponder_keyboardWillHideNotification
    r.record("compiles", true)
}
