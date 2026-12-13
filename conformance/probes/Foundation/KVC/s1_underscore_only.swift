// SPDX-License-Identifier: Apache-2.0
// S1: only _set<Key>: exists.
import Foundation
import ProbeKit

private final class Under: NSObject {
    var log: [String] = []
    @objc func _setK(_ v: Any?) { log.append("_setK") }
    override func setValue(_ value: Any?, forUndefinedKey key: String) { log.append("undefined:" + key) }
}

func probe_Foundation_KVC_s1_underscore_only(_ r: Recorder) {
    let o = Under()
    o.setValue(1, forKey: "k")
    r.record("log", o.log)
}
