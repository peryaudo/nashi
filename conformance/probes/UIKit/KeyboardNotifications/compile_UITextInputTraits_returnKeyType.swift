// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextInputTraits_returnKeyType(_ r: Recorder) {
    let _: (any UITextInputTraits) -> UIReturnKeyType? = { $0.returnKeyType }
    r.record("compiled", true)
}
