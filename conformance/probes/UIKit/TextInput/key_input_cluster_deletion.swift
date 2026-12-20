// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_key_input_cluster_deletion(_ r: Recorder) {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 180, height: 40))
    let input: any UIKeyInput = field
    let samples = ["é", "e\u{301}", "🇨🇦", "\r\n", "👍🏽"]
    for (index, sample) in samples.enumerated() {
        field.text = ""
        input.insertText("a" + sample)
        input.deleteBackward()
        r.record("text\(index)", field.text)
        r.record("scalars\(index)", field.text?.unicodeScalars.count)
    }
}
