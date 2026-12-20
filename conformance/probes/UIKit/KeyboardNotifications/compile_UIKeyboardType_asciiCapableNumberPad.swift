// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIKeyboardType_asciiCapableNumberPad(_ r: Recorder) {
    let _: () -> UIKeyboardType = { .asciiCapableNumberPad }
    r.record("compiled", true)
}
