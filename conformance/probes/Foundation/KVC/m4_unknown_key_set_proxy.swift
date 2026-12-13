// SPDX-License-Identifier: Apache-2.0
// M4: mutableSetValue for an unknown key with both undefined-key overrides in place.
import Foundation
import ProbeKit

private final class Open: NSObject {
    var log: [String] = []
    var backing = NSSet()
    override func value(forUndefinedKey key: String) -> Any? {
        log.append("get:" + key)
        return backing
    }
    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        log.append("set:" + key)
        backing = (value as? NSSet) ?? NSSet()
    }
}

func probe_Foundation_KVC_m4_unknown_key_set_proxy(_ r: Recorder) {
    let o = Open()
    let p = o.mutableSetValue(forKey: "zzz")
    p.add("x")
    r.record("backing", (o.backing.allObjects).compactMap { $0 as? String })
    r.record("log", o.log)
}
