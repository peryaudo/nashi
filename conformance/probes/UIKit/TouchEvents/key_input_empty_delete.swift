// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_key_input_empty_delete(_ r: Recorder) {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 180, height: 40))
    field.text = ""
    let input: any UIKeyInput = field
    input.deleteBackward()
    r.record("text", field.text)
    r.record("hasText", input.hasText)
    input.insertText("")
    r.record("afterEmptyInsert", input.hasText)
}
