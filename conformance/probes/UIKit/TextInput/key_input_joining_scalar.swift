// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_key_input_joining_scalar(_ r: Recorder) {
    let field = UITextField(frame: .zero)
    let input: any UIKeyInput = field
    input.insertText("e")
    input.insertText("\u{0301}")
    r.record("joined", field.text?.unicodeScalars.map { $0.value })
    input.deleteBackward()
    r.record("afterDelete", field.text?.unicodeScalars.map { $0.value })
    r.record("hasText", input.hasText)
}
