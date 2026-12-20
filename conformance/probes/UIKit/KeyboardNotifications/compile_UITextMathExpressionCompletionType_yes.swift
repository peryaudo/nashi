// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextMathExpressionCompletionType_yes(_ r: Recorder) {
    let _: () -> UITextMathExpressionCompletionType = { .yes }
    r.record("compiled", true)
}
