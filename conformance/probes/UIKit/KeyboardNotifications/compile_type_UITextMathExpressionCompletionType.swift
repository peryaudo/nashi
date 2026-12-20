// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_type_UITextMathExpressionCompletionType(_ r: Recorder) {
    let _: UITextMathExpressionCompletionType.Type = UITextMathExpressionCompletionType.self
    r.record("compiled", true)
}
