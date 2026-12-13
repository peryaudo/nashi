// SPDX-License-Identifier: Apache-2.0
// T1: _set<Key> alone runs when set<Key>: is absent.
import Foundation
import ProbeKit

private final class Under: NSObject {
    var log: [String] = []
    @objc func _setW(_ v: Any?) { log.append("_setW") }
}

func probe_Foundation_KVC_s1_setter_order_other(_ r: Recorder) {
    let o = Under()
    o.setValue("v", forKey: "w")
    r.record("log", o.log)
}
