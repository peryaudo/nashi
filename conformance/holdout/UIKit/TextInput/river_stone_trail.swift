// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_river_stone_trail(_ r: Recorder) {
    let field = UITextField(frame: .zero)
    let input: any UIKeyInput = field
    field.text = "yz"
    input.deleteBackward()
    r.record("afterDelete", field.text)
    input.insertText("m")
    input.insertText("n")
    r.record("afterInsert", field.text)
    r.record("focused", field.isFirstResponder)
}
