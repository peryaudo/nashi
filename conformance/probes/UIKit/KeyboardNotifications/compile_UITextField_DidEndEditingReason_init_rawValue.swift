// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextField_DidEndEditingReason_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UITextField.DidEndEditingReason? = { UITextField.DidEndEditingReason(rawValue: $0) }
    r.record("compiled", true)
}
