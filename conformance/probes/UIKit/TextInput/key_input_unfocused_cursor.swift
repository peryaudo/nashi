// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_key_input_unfocused_cursor(_ r: Recorder) {
    let field = UITextField(frame: .zero)
    let input: any UIKeyInput = field
    field.text = "ab"
    input.deleteBackward()
    r.record("afterDelete", field.text)
    input.insertText("c")
    r.record("afterFirst", field.text)
    input.insertText("d")
    r.record("afterSecond", field.text)
    r.record("focused", field.isFirstResponder)
}
