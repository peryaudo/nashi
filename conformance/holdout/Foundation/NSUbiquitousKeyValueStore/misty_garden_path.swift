// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_misty_garden_path(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.misty_garden_path"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let inputs: [Any] = ["true", "YES", "1", "yes", "True", "Y", "t", "no", "0", "2", "false", "", " 1", 2, -1, 0, -0.25, 0.0, Double.nan, Date(timeIntervalSinceReferenceDate: 1), Data([1]), [1], ["x": 1]]
    for (index, value) in inputs.enumerated() {
        s.set(value, forKey: key)
        r.record(String(index), s.bool(forKey: key))
    }
}
