// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_focus_detached_field_acquisition(_ r: Recorder) {
    let field = UITextField(frame: .zero)
    field.text = "seed"
    r.record("eligible", field.canBecomeFirstResponder)
    r.record("acquired", field.becomeFirstResponder())
    r.record("focused", field.isFirstResponder)
}
