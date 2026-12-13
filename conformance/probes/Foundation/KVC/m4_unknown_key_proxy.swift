// SPDX-License-Identifier: Apache-2.0
// M4: mutableArrayValue for an unknown key with the undefined-key overrides in place.
import Foundation
import ProbeKit

private final class Open: NSObject {
    var log: [String] = []
    var backing: [Any] = []
    override func value(forUndefinedKey key: String) -> Any? {
        log.append("get:" + key)
        return backing as NSArray
    }
    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        log.append("set:" + key)
        backing = (value as? NSArray).map { $0.map { $0 } } ?? []
    }
}

func probe_Foundation_KVC_m4_unknown_key_proxy(_ r: Recorder) {
    let o = Open()
    let p = o.mutableArrayValue(forKey: "zzz")
    r.record("count_before", p.count)
    p.add("x")
    r.record("count_after", p.count)
    r.record("backing", o.backing.compactMap { $0 as? String })
    r.record("log_has_get", o.log.contains("get:zzz"))
    r.record("log_has_set", o.log.contains("set:zzz"))
}
