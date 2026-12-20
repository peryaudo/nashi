// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextSpellCheckingType_yes(_ r: Recorder) {
    let _: () -> UITextSpellCheckingType = { .yes }
    r.record("compiled", true)
}
