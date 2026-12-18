// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_double_conversion(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.double_conversion"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let inputs: [Any] = ["123.4", "1e3", " 1.5", "1.5x", "0x10", "inf", "nan", "abc", "", Int64.max, Float(0.1), true, Date(timeIntervalSinceReferenceDate: 1), Data([1]), [1]]
    for (index, value) in inputs.enumerated() {
        s.set(value, forKey: key)
        r.record(String(index), String(s.double(forKey: key).bitPattern))
    }
}
