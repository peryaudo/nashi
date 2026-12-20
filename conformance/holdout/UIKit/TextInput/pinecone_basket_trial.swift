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
func probe_UIKit_TextInput_pinecone_basket_trial(_ r: Recorder) {
    let field = UITextField(frame: .zero)
    let decision = DecisionDelegate()
    field.delegate = decision
    decision.allowBegin = false
    r.record("eligible", field.canBecomeFirstResponder)
    r.record("events", decision.events)
    decision.events.removeAll()
    decision.allowBegin = true
    r.record("eligibleAgain", field.canBecomeFirstResponder)
    r.record("againEvents", decision.events)
}
