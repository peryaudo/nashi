// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_marble_pebble_collection(_ r: Recorder) {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 120, height: 30))
    let input: any UIKeyInput = field
    for (index, sample) in ["o\u{308}", "🇯🇵", "👋🏻"].enumerated() {
        field.text = ""
        input.insertText("z" + sample)
        input.deleteBackward()
        r.record("value\(index)", field.text)
        r.record("scalars\(index)", field.text?.unicodeScalars.count)
    }
}
