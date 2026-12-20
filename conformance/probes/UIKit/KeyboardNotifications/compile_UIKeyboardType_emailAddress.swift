// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIKeyboardType_emailAddress(_ r: Recorder) {
    let _: () -> UIKeyboardType = { .emailAddress }
    r.record("compiled", true)
}
