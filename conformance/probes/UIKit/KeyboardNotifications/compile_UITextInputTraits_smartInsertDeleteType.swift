// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextInputTraits_smartInsertDeleteType(_ r: Recorder) {
    let _: (any UITextInputTraits) -> UITextSmartInsertDeleteType? = { $0.smartInsertDeleteType }
    r.record("compiled", true)
}
