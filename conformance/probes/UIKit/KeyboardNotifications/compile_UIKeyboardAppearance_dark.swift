// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIKeyboardAppearance_dark(_ r: Recorder) {
    let _: () -> UIKeyboardAppearance = { .dark }
    r.record("compiled", true)
}
