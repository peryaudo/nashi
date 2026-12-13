// SPDX-License-Identifier: Apache-2.0
// M4: add through an ordered-set proxy of an unknown key with only the undefined-key setter overridden; no proxy read.
import Foundation
import ProbeKit

private final class SetterOnly: NSObject {
    var log: [String] = []
    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        log.append("set:" + key)
    }
}

func probe_Foundation_KVC_m4_unknown_key_ordered_set_proxy_setter_only_add(_ r: Recorder) {
    let o = SetterOnly()
    let p = o.mutableOrderedSetValue(forKey: "zzz")
    p.add("x")
    r.record("log_after_add", o.log)
}
