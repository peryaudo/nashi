// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextInputTraits_isSecureTextEntry(_ r: Recorder) {
    let _: (any UITextInputTraits) -> Bool? = { $0.isSecureTextEntry }
    r.record("compiled", true)
}
