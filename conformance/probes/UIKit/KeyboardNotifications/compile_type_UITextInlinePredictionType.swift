// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_type_UITextInlinePredictionType(_ r: Recorder) {
    let _: UITextInlinePredictionType.Type = UITextInlinePredictionType.self
    r.record("compiled", true)
}
