// SPDX-License-Identifier: Apache-2.0
// M4: count of a ordered_set proxy for an unknown key with only the undefined-key setter overridden.
import Foundation
import ProbeKit

private final class SetterOnly: NSObject {
    var log: [String] = []
    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        log.append("set:" + key)
    }
}

func probe_Foundation_KVC_m4_unknown_key_ordered_set_proxy_setter_only_count(_ r: Recorder) {
    let o = SetterOnly()
    let p = o.mutableOrderedSetValue(forKey: "zzz")
    r.record("count", p.count)
    r.record("log", o.log)
}
