// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_longLong_decimal_text_boundaries(_ r: Recorder) {
    let store = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.longLong_decimal_text_boundaries"
    store.removeObject(forKey: key)
    defer { store.removeObject(forKey: key) }

    let inputs = ["9223372036854775807", "9223372036854775808",
                  "-9223372036854775808", "-9223372036854775809",
                  "7", " 7", "7 ", " 7 ", "7\t"]
    for (index, input) in inputs.enumerated() {
        store.set(input, forKey: key)
        r.record(String(index), store.longLong(forKey: key))
    }
}
