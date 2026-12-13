// SPDX-License-Identifier: Apache-2.0
// M4: mutableArrayValue for an unknown key with only the undefined-key setter overridden.
import Foundation
import ProbeKit

private final class SetterOnly: NSObject {
    var log: [String] = []
    var received: [String] = []
    override func value(forUndefinedKey key: String) -> Any? {
        log.append("get:" + key)
        return NSArray()
    }
    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        log.append("set:" + key)
        received = (value as? NSArray)?.compactMap { $0 as? String } ?? []
    }
}

func probe_Foundation_KVC_m4_unknown_key_proxy_setter_only(_ r: Recorder) {
    let o = SetterOnly()
    let p = o.mutableArrayValue(forKey: "zzz")
    r.record("log_after_create", o.log)
    p.add("x")
    r.record("log_after_add", o.log)
    r.record("received", o.received)
}
