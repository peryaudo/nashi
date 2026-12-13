// SPDX-License-Identifier: Apache-2.0
// T5: a nil for a Double property reaches the override.
import Foundation
import ProbeKit

private final class Gauge: NSObject {
    @objc var level: Double = 4.5
    var keys: [String] = []
    override func setNilValueForKey(_ key: String) {
        keys.append(key)
        level = -2.5
    }
}

func probe_Foundation_KVC_s4_nil_override_other(_ r: Recorder) {
    let o = Gauge()
    o.setValue(nil, forKey: "level")
    r.record("level", o.level)
    r.record("keys", o.keys)
}
