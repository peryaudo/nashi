// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class AvailableActionTarget: NSObject {
    var calls = 0
    @objc func receive() { calls += 1 }
}

@MainActor
func probe_UIKit_TouchEvents_application_action_selector_availability(_ r: Recorder) {
    let target = AvailableActionTarget()
    let missing = NSSelectorFromString("nashiTouchMissingAction")
    let available = #selector(AvailableActionTarget.receive)
    r.record("missingResponds", target.responds(to: missing))
    r.record("availableResponds", target.responds(to: available))
    r.record("handled", UIApplication.shared.sendAction(available, to: target, from: nil, for: nil))
    r.record("calls", target.calls)
}
