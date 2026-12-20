// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_key_input_storage_transitions(_ r: Recorder) {
    let field = UITextField(frame: .zero)
    let input: any UIKeyInput = field
    let values: [String?] = [nil, "", "x", " ", nil]
    for (index, value) in values.enumerated() {
        field.text = value
        r.record("text\(index)", field.text)
        r.record("has\(index)", input.hasText)
    }
}
