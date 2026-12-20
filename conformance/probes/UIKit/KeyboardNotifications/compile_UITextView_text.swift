// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextView_text(_ r: Recorder) {
    let _: (UITextView) -> String? = { $0.text }
    let _: (UITextView, String?) -> Void = { $0.text = $1 }
    r.record("compiled", true)
}
