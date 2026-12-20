// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextView_deleteBackward(_ r: Recorder) {
    let _: (UITextView) -> Void = { $0.deleteBackward() }
    r.record("compiled", true)
}
