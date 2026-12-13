// SPDX-License-Identifier: Apache-2.0
// T5: a nil for an Int property reaches an overridden setNilValueForKey.
import Foundation
import ProbeKit

private final class NilAware: NSObject {
    @objc var i: Int = 5
    var keys: [String] = []
    override func setNilValueForKey(_ key: String) {
        keys.append(key)
        i = -1
    }
}

func probe_Foundation_KVC_s4_nil_override(_ r: Recorder) {
    let o = NilAware()
    o.setValue(nil, forKey: "i")
    r.record("i", o.i)
    r.record("keys", o.keys)
}
