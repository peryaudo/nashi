// SPDX-License-Identifier: Apache-2.0
// U4: the override gets the key as given.
import Foundation
import ProbeKit

private final class Ud: NSObject {
    var log: [String] = []
    override func value(forUndefinedKey key: String) -> Any? { "u:" + key }
    override func setValue(_ value: Any?, forUndefinedKey key: String) { log.append(key) }
}

func probe_Foundation_KVC_u4_override_get_other(_ r: Recorder) {
    let o = Ud()
    r.record("a", o.value(forKey: "alpha") as? String)
    r.record("b", o.value(forKey: "beta") as? String)
}
