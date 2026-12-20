// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextField_hasText(_ r: Recorder) {
    let _: (UITextField) -> Bool = { $0.hasText }
    r.record("compiled", true)
}
