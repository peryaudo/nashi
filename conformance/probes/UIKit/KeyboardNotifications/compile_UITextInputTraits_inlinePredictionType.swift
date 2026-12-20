// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextInputTraits_inlinePredictionType(_ r: Recorder) {
    let _: (any UITextInputTraits) -> UITextInlinePredictionType? = { $0.inlinePredictionType }
    r.record("compiled", true)
}
