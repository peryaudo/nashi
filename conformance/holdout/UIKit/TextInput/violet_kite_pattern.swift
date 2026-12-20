// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_violet_kite_pattern(_ r: Recorder) {
    let field = UITextField(frame: .zero)
    let input: any UIKeyInput = field
    field.text = "a\u{2028}b"
    r.record("assigned", field.text?.unicodeScalars.map { $0.value })
    field.text = ""
    input.insertText("a\u{2028}b")
    r.record("inserted", field.text?.unicodeScalars.map { $0.value })
}
