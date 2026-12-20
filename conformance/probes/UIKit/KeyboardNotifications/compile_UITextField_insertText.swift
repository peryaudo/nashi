// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextField_insertText(_ r: Recorder) {
    let _: (UITextField, String) -> Void = { $0.insertText($1) }
    r.record("compiled", true)
}
