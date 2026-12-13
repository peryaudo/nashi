// SPDX-License-Identifier: Apache-2.0
// D2: an NSNull for an Int property reaches setNilValueForKey.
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

func probe_Foundation_KVC_d4_set_values_null_int(_ r: Recorder) {
    let o = NilAware()
    o.setValuesForKeys(["i": NSNull()])
    r.record("i", o.i)
    r.record("keys", o.keys)
}
