// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

private nonisolated func reference_compile_UIApplication_keyboardWillShowNotification() -> NSNotification.Name {
    UIApplication.keyboardWillShowNotification
}

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIApplication_keyboardWillShowNotification(_ r: Recorder) {
    _ = reference_compile_UIApplication_keyboardWillShowNotification
    r.record("compiles", true)
}
