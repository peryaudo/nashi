// SPDX-License-Identifier: Apache-2.0
// The input traits of a text field that SwiftUI's modifiers set, declared after docs/spec/SwiftUI/TextFields.md.

extension UITextField {
    public var keyboardType: UIKeyboardType {
        get { storedKeyboardType }
        set { storedKeyboardType = newValue }
    }
    public var returnKeyType: UIReturnKeyType {
        get { storedReturnKeyType }
        set { storedReturnKeyType = newValue }
    }
    public var autocapitalizationType: UITextAutocapitalizationType {
        get { storedAutocapitalizationType }
        set { storedAutocapitalizationType = newValue }
    }
}
