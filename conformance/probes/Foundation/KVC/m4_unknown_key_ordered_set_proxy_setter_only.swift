// SPDX-License-Identifier: Apache-2.0
// M4: mutating a ordered_set proxy for an unknown key with only the undefined-key setter overridden.
import Foundation
import ProbeKit

private final class SetterOnly: NSObject {
    var log: [String] = []
    var received: [String] = []
    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        log.append("set:" + key)
        if let s = value as? NSSet { received = s.allObjects.compactMap { $0 as? String }.sorted() }
        else if let s = value as? NSOrderedSet { received = s.array.compactMap { $0 as? String } }
    }
}

func probe_Foundation_KVC_m4_unknown_key_ordered_set_proxy_setter_only(_ r: Recorder) {
    let o = SetterOnly()
    let p = o.mutableOrderedSetValue(forKey: "zzz")
    p.add("x")
    r.record("log_after_add", o.log)
    r.record("received", o.received)
    r.record("count_after", p.count)
}
