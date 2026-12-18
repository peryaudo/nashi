// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_double_nan(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.double_nan"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(Double.nan, forKey: key)
    r.record("completed", true)
    r.record("present", s.object(forKey: key) != nil)
    r.record("bits", String(s.double(forKey: key).bitPattern))
}
