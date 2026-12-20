// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

private nonisolated func reference_compile_UIResponder_keyboardFrameEndUserInfoKey() -> String {
    UIResponder.keyboardFrameEndUserInfoKey
}

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIResponder_keyboardFrameEndUserInfoKey(_ r: Recorder) {
    _ = reference_compile_UIResponder_keyboardFrameEndUserInfoKey
    r.record("compiles", true)
}
