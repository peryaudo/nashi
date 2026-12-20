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
    private var storedText = ""
    // key_input_nil_text: a nil assignment is read back as the empty string.
    open var text: String? {
        get { storedText }
        set { storedText = newValue ?? "" }
    }
    open var hasText: Bool { !storedText.isEmpty }
    open func insertText(_ text: String) {
        storedText.append(contentsOf: text)
    }
    open func deleteBackward() {
        if !storedText.isEmpty { storedText.removeLast() }
    }
    // docs/spec/UIKit/TouchEvents.md: editable field focus in the live scenario.
    open override var canBecomeFirstResponder: Bool { true }
    open override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !touches.isEmpty { _ = becomeFirstResponder() }
    }
}
