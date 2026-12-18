// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_data_wrong_kind(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.data_wrong_kind"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set("data", forKey: key)
    r.record("converted", s.data(forKey: key).map { Array($0) })
}
