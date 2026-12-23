// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class NestedActionTarget: NSObject {
    var log: [String] = []
    var innerResult: Bool?
    var second: NestedSecondTarget?
    @MainActor @objc func outer() {
        log.append("outerStart")
        innerResult = UIApplication.shared.sendAction(#selector(NestedSecondTarget.inner), to: second, from: nil, for: nil)
        log.append("outerEnd")
    }
}

private final class NestedSecondTarget: NSObject {
    var owner: NestedActionTarget?
    @objc func inner() { owner?.log.append("inner") }
}

@MainActor
func probe_UIKit_UIApplication_send_action_reentrant(_ r: Recorder) {
    let target = NestedActionTarget()
    let second = NestedSecondTarget()
    second.owner = target
    target.second = second
    r.record("outerResult", UIApplication.shared.sendAction(#selector(NestedActionTarget.outer), to: target, from: nil, for: nil))
    r.record("innerResult", target.innerResult)
    r.record("log", target.log)
    second.owner = nil
}
