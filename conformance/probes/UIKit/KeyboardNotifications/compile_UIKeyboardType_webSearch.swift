// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIKeyboardType_webSearch(_ r: Recorder) {
    let _: () -> UIKeyboardType = { .webSearch }
    r.record("compiled", true)
}
