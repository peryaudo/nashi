// SPDX-License-Identifier: Apache-2.0
// U4: a key path that continues after an overridden undefined key; the call is last and may end the process.
import Foundation
import ProbeKit

private final class Ud: NSObject {
    var log: [String] = []
    override func value(forUndefinedKey key: String) -> Any? { "u:" + key }
    override func setValue(_ value: Any?, forUndefinedKey key: String) { log.append(key) }
}

func probe_Foundation_KVC_u4_override_key_path(_ r: Recorder) {
    let o = Ud()
    r.record("first", o.value(forKey: "nope") as? String)
    r.record("through", o.value(forKeyPath: "nope.x") as? String)
}
