// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextInlinePredictionType_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UITextInlinePredictionType? = { UITextInlinePredictionType(rawValue: $0) }
    r.record("compiled", true)
}
