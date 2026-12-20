// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIKeyboardType_numberPad(_ r: Recorder) {
    let _: () -> UIKeyboardType = { .numberPad }
    r.record("compiled", true)
}
