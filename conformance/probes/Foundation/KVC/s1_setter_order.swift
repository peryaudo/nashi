// SPDX-License-Identifier: Apache-2.0
// T1: set<Key>: runs before _set<Key>.
import Foundation
import ProbeKit

private final class Both: NSObject {
    var log: [String] = []
    @objc func setK(_ v: Any?) { log.append("setK") }
    @objc func _setK(_ v: Any?) { log.append("_setK") }
}

func probe_Foundation_KVC_s1_setter_order(_ r: Recorder) {
    let o = Both()
    o.setValue(1, forKey: "k")
    r.record("log", o.log)
}
