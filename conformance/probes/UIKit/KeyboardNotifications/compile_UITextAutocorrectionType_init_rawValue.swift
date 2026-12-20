// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextAutocorrectionType_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UITextAutocorrectionType? = { UITextAutocorrectionType(rawValue: $0) }
    r.record("compiled", true)
}
