// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_bool_conversion(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.bool_conversion"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let inputs: [Any] = ["true", "YES", "1", "yes", "TRUE", "Y", "t", "no", "0", "2", "abc", "", " 1", 2, -1, 0, 0.5, 0.0, Double.nan, Date(timeIntervalSinceReferenceDate: 1), Data([1]), [1], ["x": 1]]
    for (index, value) in inputs.enumerated() {
        s.set(value, forKey: key)
        r.record(String(index), s.bool(forKey: key))
    }
}
