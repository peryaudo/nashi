// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextField_DidEndEditingReason_committed(_ r: Recorder) {
    let _: () -> UITextField.DidEndEditingReason = { .committed }
    r.record("compiled", true)
}
