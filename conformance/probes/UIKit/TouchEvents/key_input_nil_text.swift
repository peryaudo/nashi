// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_key_input_nil_text(_ r: Recorder) {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 180, height: 40))
    let input: any UIKeyInput = field
    r.record("initialText", field.text)
    r.record("initialHasText", input.hasText)

    field.text = "previous"
    field.text = nil
    r.record("assignedNilText", field.text)
    r.record("assignedNilHasText", input.hasText)

    input.insertText("")
    r.record("emptyInsertionText", field.text)
    r.record("emptyInsertionHasText", input.hasText)

    field.text = nil
    input.deleteBackward()
    r.record("deletionText", field.text)
    r.record("deletionHasText", input.hasText)

    field.text = nil
    input.insertText("é")
    r.record("nonemptyInsertionText", field.text)
    r.record("nonemptyInsertionHasText", input.hasText)
}
