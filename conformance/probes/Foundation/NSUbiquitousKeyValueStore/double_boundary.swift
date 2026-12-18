// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_double_boundary(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.double_boundary"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(Double(-0.0), forKey: key)
    r.record("boundary", String(s.double(forKey: key).bitPattern))
}
