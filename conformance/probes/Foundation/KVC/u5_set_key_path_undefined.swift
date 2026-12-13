// SPDX-License-Identifier: Apache-2.0
// U5: setValue(_:forKeyPath:) on an undefined last key reaches the override.
import Foundation
import ProbeKit

private final class Ud: NSObject {
    var log: [String] = []
    override func value(forUndefinedKey key: String) -> Any? { "u:" + key }
    override func setValue(_ value: Any?, forUndefinedKey key: String) { log.append(key) }
}

func probe_Foundation_KVC_u5_set_key_path_undefined(_ r: Recorder) {
    let o = Ud()
    o.setValue(1, forKeyPath: "gone")
    r.record("log", o.log)
}
