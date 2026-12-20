// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextInputTraits_keyboardAppearance(_ r: Recorder) {
    let _: (any UITextInputTraits) -> UIKeyboardAppearance? = { $0.keyboardAppearance }
    r.record("compiled", true)
}
