// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class SenderActionTarget: NSObject {
    var sawNil: [Bool] = []
    @objc func receive(_ sender: Any?) { sawNil.append(sender == nil) }
}

@MainActor
func probe_UIKit_UIApplication_send_action_nil_sender_argument(_ r: Recorder) {
    let target = SenderActionTarget()
    r.record("handled", UIApplication.shared.sendAction(#selector(SenderActionTarget.receive(_:)), to: target, from: nil, for: nil))
    r.record("senderWasNil", target.sawNil)
}
