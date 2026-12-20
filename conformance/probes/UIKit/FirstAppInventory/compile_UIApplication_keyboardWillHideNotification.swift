// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

private nonisolated func reference_compile_UIApplication_keyboardWillHideNotification() -> NSNotification.Name {
    UIApplication.keyboardWillHideNotification
}

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIApplication_keyboardWillHideNotification(_ r: Recorder) {
    _ = reference_compile_UIApplication_keyboardWillHideNotification
    r.record("compiles", true)
}
