// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextInputTraits_mathExpressionCompletionType(_ r: Recorder) {
    let _: (any UITextInputTraits) -> UITextMathExpressionCompletionType? = { $0.mathExpressionCompletionType }
    r.record("compiled", true)
}
