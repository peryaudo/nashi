// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextInputTraits_autocorrectionType(_ r: Recorder) {
    let _: (any UITextInputTraits) -> UITextAutocorrectionType? = { $0.autocorrectionType }
    r.record("compiled", true)
}
