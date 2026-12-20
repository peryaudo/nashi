// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIReturnKeyType_continue(_ r: Recorder) {
    let _: () -> UIReturnKeyType = { .continue }
    r.record("compiled", true)
}
