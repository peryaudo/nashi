// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextInlinePredictionType_no(_ r: Recorder) {
    let _: () -> UITextInlinePredictionType = { .no }
    r.record("compiled", true)
}
