// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_key_input_insertion_position(_ r: Recorder) {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 180, height: 40))
    field.text = "ab"
    let input: any UIKeyInput = field
    input.insertText("c")
    r.record("text", field.text)
    r.record("hasText", input.hasText)
}
