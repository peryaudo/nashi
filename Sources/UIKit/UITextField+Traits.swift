// SPDX-License-Identifier: Apache-2.0
// The input traits of a text field that SwiftUI's modifiers set, declared after docs/spec/SwiftUI/TextFields.md.
internal import NashiRuntime

extension UITextField {
    public var keyboardType: UIKeyboardType {
        get { nashiUnimplemented("UITextField.keyboardType") }
        set { nashiUnimplemented("UITextField.keyboardType") }
    }
    public var returnKeyType: UIReturnKeyType {
        get { nashiUnimplemented("UITextField.returnKeyType") }
        set { nashiUnimplemented("UITextField.returnKeyType") }
    }
    public var autocapitalizationType: UITextAutocapitalizationType {
        get { nashiUnimplemented("UITextField.autocapitalizationType") }
        set { nashiUnimplemented("UITextField.autocapitalizationType") }
    }
}
