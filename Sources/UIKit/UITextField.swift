// SPDX-License-Identifier: Apache-2.0

// Partial nominal declarations and editing behavior: docs/spec/UIKit/TouchEvents.md.
import Foundation
import CoreGraphics

@MainActor
@objc(UITextInputTraits)
public protocol UITextInputTraits {}

@MainActor
@objc(UIKeyInput)
public protocol UIKeyInput: UITextInputTraits {
    var hasText: Bool { get }
    func insertText(_ text: String)
    func deleteBackward()
}

@MainActor
@objc(UIControl)
open class UIControl: UIView {}

@MainActor
@objc(UITextField)
open class UITextField: UIControl, UIKeyInput {
    open var text: String?
    open var hasText: Bool { !(text?.isEmpty ?? true) }
    open func insertText(_ text: String) {
        guard !text.isEmpty else { return }
        self.text = (self.text ?? "") + text
    }
    open func deleteBackward() {
        guard hasText else { return }
        text?.removeLast()
    }
    // docs/spec/UIKit/TouchEvents.md: editable field focus in the live scenario.
    open override var canBecomeFirstResponder: Bool { true }
    open override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !touches.isEmpty { _ = becomeFirstResponder() }
    }
}
