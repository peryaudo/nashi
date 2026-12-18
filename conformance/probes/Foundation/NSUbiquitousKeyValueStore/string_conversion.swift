// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_string_conversion(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.string_conversion"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let inputs: [Any] = [123, -0.0, 1.5, 0.1, Float(0.1), 1e30, Int64.min, true, false, Date(timeIntervalSinceReferenceDate: 1), Data([97, 98, 99]), [1], ["a": 1]]
    for (index, value) in inputs.enumerated() {
        s.set(value, forKey: key)
        r.record(String(index), s.string(forKey: key))
    }
}
