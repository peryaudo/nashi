// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_data_removal(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.data_removal"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(Data([0, 128, 255]), forKey: key)
    s.removeObject(forKey: key)
    r.record("removed", s.data(forKey: key).map { Array($0) })
}
