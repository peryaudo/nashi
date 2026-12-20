// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_key_input_insert(_ r: Recorder) {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 180, height: 40))
    field.text = ""
    let input: any UIKeyInput = field
    r.record("before", input.hasText)
    input.insertText("café")
    r.record("text", field.text)
    r.record("after", input.hasText)
}
