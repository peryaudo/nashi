// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextAutocorrectionType_default(_ r: Recorder) {
    let _: () -> UITextAutocorrectionType = { .default }
    r.record("compiled", true)
}
