// SPDX-License-Identifier: Apache-2.0
// M4: mutableOrderedSetValue for an unknown key with both undefined-key overrides in place.
import Foundation
import ProbeKit

private final class Open: NSObject {
    var log: [String] = []
    var backing = NSOrderedSet()
    override func value(forUndefinedKey key: String) -> Any? {
        log.append("get:" + key)
        return backing
    }
    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        log.append("set:" + key)
        backing = (value as? NSOrderedSet) ?? NSOrderedSet()
    }
}

func probe_Foundation_KVC_m4_unknown_key_ordered_set_proxy(_ r: Recorder) {
    let o = Open()
    let p = o.mutableOrderedSetValue(forKey: "zzz")
    p.add("x")
    r.record("backing", o.backing.array.compactMap { $0 as? String })
    r.record("log", o.log)
}
