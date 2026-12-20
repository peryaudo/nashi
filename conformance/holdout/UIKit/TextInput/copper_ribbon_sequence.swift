// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_copper_ribbon_sequence(_ r: Recorder) {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 120, height: 30))
    field.text = "xyz"
    let input: any UIKeyInput = field
    input.insertText("42")
    r.record("value", field.text)
    r.record("nonempty", input.hasText)
}
