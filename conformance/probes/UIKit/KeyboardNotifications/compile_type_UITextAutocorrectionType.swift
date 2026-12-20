// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_type_UITextAutocorrectionType(_ r: Recorder) {
    let _: UITextAutocorrectionType.Type = UITextAutocorrectionType.self
    r.record("compiled", true)
}
