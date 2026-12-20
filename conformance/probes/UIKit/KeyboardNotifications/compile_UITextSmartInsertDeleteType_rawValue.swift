// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextSmartInsertDeleteType_rawValue(_ r: Recorder) {
    let _: (UITextSmartInsertDeleteType) -> Int = { $0.rawValue }
    r.record("compiled", true)
}
