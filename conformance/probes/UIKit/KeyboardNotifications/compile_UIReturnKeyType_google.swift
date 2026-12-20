// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIReturnKeyType_google(_ r: Recorder) {
    let _: () -> UIReturnKeyType = { .google }
    r.record("compiled", true)
}
