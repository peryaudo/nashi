// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

private final class WillingResponder: UIResponder {
    override var canBecomeFirstResponder: Bool { true }
}

@MainActor
func probe_UIKit_TextInput_focus_non_view_responder(_ r: Recorder) {
    let responder = WillingResponder()
    r.record("eligible", responder.canBecomeFirstResponder)
    r.record("result", responder.becomeFirstResponder())
    r.record("focused", responder.isFirstResponder)
    if responder.isFirstResponder { _ = responder.resignFirstResponder() }
}
