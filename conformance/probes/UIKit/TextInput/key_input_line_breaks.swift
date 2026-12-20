// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_key_input_line_breaks(_ r: Recorder) {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 180, height: 40))
    let input: any UIKeyInput = field
    for (index, sample) in ["a\nb", "\r"].enumerated() {
        field.text = ""
        input.insertText(sample)
        r.record("inserted\(index)", field.text)
        r.record("insertedScalars\(index)", field.text?.unicodeScalars.map { $0.value })
        field.text = sample
        r.record("assigned\(index)", field.text)
        r.record("assignedScalars\(index)", field.text?.unicodeScalars.map { $0.value })
    }
}
