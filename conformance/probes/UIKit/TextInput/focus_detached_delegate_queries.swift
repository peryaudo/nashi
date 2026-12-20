// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class DecisionDelegate: NSObject, UITextFieldDelegate {
    var allowBegin = true
    var allowEnd = true
    var events: [String] = []
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        events.append("begin")
        return allowBegin
    }
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        events.append("end")
        return allowEnd
    }
}

@MainActor
func probe_UIKit_TextInput_focus_detached_delegate_queries(_ r: Recorder) {
    let field = UITextField(frame: .zero)
    let decision = DecisionDelegate()
    field.delegate = decision
    r.record("allowed", field.canBecomeFirstResponder)
    r.record("allowedEvents", decision.events)
    decision.allowBegin = false
    decision.events.removeAll()
    r.record("refused", field.canBecomeFirstResponder)
    r.record("refusedEvents", decision.events)
}
