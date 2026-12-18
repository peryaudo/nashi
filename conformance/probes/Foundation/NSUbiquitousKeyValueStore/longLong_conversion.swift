// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_longLong_conversion(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.longLong_conversion"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let inputs: [Any] = [2.67, -2.67, 1e30, -1e30, Double.nan, Double.infinity, Int64.max, Int64.min, UInt64.max, true, "123", " 123", "123 ", "+5", "123abc", "12.7", "1e3", "0x10", "9223372036854775808", "abc", "", Date(timeIntervalSinceReferenceDate: 1), Data([1]), [1]]
    for (index, value) in inputs.enumerated() {
        s.set(value, forKey: key)
        r.record(String(index), s.longLong(forKey: key))
    }
}
