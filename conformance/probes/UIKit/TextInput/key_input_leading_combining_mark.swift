// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_key_input_leading_combining_mark(_ r: Recorder) {
    let field = UITextField(frame: .zero)
    let input: any UIKeyInput = field
    field.text = "\u{0301}z"
    r.record("assigned", field.text?.unicodeScalars.map { $0.value })
    input.insertText("e")
    r.record("inserted", field.text?.unicodeScalars.map { $0.value })
    input.deleteBackward()
    r.record("deleted", field.text?.unicodeScalars.map { $0.value })
    input.insertText("x")
    r.record("nextInsertion", field.text?.unicodeScalars.map { $0.value })
    r.record("focused", field.isFirstResponder)
}
