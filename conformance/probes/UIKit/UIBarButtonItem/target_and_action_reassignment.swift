// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class Receiver: NSObject {
    @objc func fire() {}
}

@MainActor
func probe_UIKit_UIBarButtonItem_target_and_action_reassignment(_ r: Recorder) {
    let first = Receiver(), second = Receiver()
    let item = UIBarButtonItem()
    item.target = first
    r.record("first", item.target === first)
    r.record("actionStillNil", item.action == nil)
    item.action = #selector(Receiver.fire)
    item.target = second
    r.record("second", item.target === second)
    item.target = nil
    r.record("cleared", item.target == nil)
    r.record("actionKept", item.action == #selector(Receiver.fire))
    item.action = nil
    r.record("actionCleared", item.action == nil)
}
