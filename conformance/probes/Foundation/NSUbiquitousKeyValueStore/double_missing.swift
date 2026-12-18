// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_double_missing(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.double_missing"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    r.record("missing", String(s.double(forKey: key).bitPattern))
}
