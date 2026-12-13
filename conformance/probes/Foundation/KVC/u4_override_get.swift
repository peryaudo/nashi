// SPDX-License-Identifier: Apache-2.0
// U4: an overridden value(forUndefinedKey:) answers for a missing key.
import Foundation
import ProbeKit

private final class Ud: NSObject {
    var log: [String] = []
    override func value(forUndefinedKey key: String) -> Any? { "u:" + key }
    override func setValue(_ value: Any?, forUndefinedKey key: String) { log.append(key) }
}

func probe_Foundation_KVC_u4_override_get(_ r: Recorder) {
    r.record("value", Ud().value(forKey: "nope") as? String)
}
