// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class IdleActionReceiver: NSObject {
    var calls = 0
    @objc func receive() { calls += 1 }
}

@MainActor
func probe_UIKit_TouchEvents_recognizer_idle_target_changes(_ r: Recorder) {
    let target = IdleActionReceiver()
    let recognizer = UITapGestureRecognizer()
    let action = #selector(IdleActionReceiver.receive)
    recognizer.addTarget(target, action: action)
    recognizer.addTarget(target, action: action)
    recognizer.removeTarget(target, action: action)
    recognizer.addTarget(target, action: action)
    recognizer.removeTarget(nil, action: nil)
    r.record("calls", target.calls)
    r.record("state", recognizer.state.rawValue)
}
