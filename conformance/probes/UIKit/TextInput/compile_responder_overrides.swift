// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

private final class OverridingResponder: UIResponder {
    override var canBecomeFirstResponder: Bool { super.canBecomeFirstResponder }
    override var canResignFirstResponder: Bool { super.canResignFirstResponder }
    override var isFirstResponder: Bool { super.isFirstResponder }
    override func becomeFirstResponder() -> Bool { super.becomeFirstResponder() }
    override func resignFirstResponder() -> Bool { super.resignFirstResponder() }
}

@MainActor
func probe_UIKit_TextInput_compile_responder_overrides(_ r: Recorder) {
    let _: UIResponder.Type = OverridingResponder.self
    r.record("compiled", true)
}
