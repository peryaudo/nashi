// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_double_removal(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.double_removal"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(Double(3.125), forKey: key)
    s.removeObject(forKey: key)
    r.record("removed", String(s.double(forKey: key).bitPattern))
}
