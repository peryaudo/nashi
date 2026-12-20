// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_compile_conformances_UITextMathExpressionCompletionType(_ r: Recorder) {
    func require<T: BitwiseCopyable & Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}
    require(UITextMathExpressionCompletionType.self)
    r.record("compiled", true)
}
