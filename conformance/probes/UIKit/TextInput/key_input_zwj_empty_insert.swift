// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_key_input_zwj_empty_insert(_ r: Recorder) {
    let field = UITextField(frame: .zero)
    let input: any UIKeyInput = field
    input.insertText("q👩‍💻")
    input.insertText("")
    r.record("afterEmpty", field.text)
    input.deleteBackward()
    r.record("afterDelete", field.text)
    r.record("hasText", input.hasText)
}
