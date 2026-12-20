// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UIReturnKeyType_rawValue(_ r: Recorder) {
    let _: (UIReturnKeyType) -> Int = { $0.rawValue }
    r.record("compiled", true)
}
