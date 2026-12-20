// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_type_UITextView(_ r: Recorder) {
    let _: UIScrollView.Type = UITextView.self
    r.record("compiled", true)
}
