// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextInputTraits_spellCheckingType(_ r: Recorder) {
    let _: (any UITextInputTraits) -> UITextSpellCheckingType? = { $0.spellCheckingType }
    r.record("compiled", true)
}
