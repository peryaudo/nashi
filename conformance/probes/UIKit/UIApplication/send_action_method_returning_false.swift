// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class RefusingActionTarget: NSObject {
    var calls = 0
    @objc func refuse() -> Bool {
        calls += 1
        return false
    }
}

@MainActor
func probe_UIKit_UIApplication_send_action_method_returning_false(_ r: Recorder) {
    let target = RefusingActionTarget()
    r.record("handled", UIApplication.shared.sendAction(#selector(RefusingActionTarget.refuse), to: target, from: nil, for: nil))
    r.record("calls", target.calls)
}
