// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_key_input_separator_scalars(_ r: Recorder) {
    let field = UITextField(frame: .zero)
    let input: any UIKeyInput = field
    let samples = ["\r\n", "\u{2028}", "\u{2029}", "\u{0085}", "\u{000B}", "\u{000C}", "\t"]
    for (index, sample) in samples.enumerated() {
        field.text = "L" + sample + "R"
        r.record("assigned\(index)", field.text?.unicodeScalars.map { $0.value })
        field.text = nil
        input.insertText("L" + sample + "R")
        r.record("inserted\(index)", field.text?.unicodeScalars.map { $0.value })
    }
}
