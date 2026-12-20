// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_UITextMathExpressionCompletionType_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UITextMathExpressionCompletionType? = { UITextMathExpressionCompletionType(rawValue: $0) }
    r.record("compiled", true)
}
