// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextMathExpressionCompletionType_no(_ r: Recorder) {
    let _: () -> UITextMathExpressionCompletionType = { .no }
    r.record("compiled", true)
}
