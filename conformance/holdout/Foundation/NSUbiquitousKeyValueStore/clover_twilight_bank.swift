// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_clover_twilight_bank(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.clover_twilight_bank"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    r.record("clean", s.synchronize())
    s.set("different", forKey: key)
    r.record("written", s.synchronize())
    r.record("repeated", s.synchronize())
    s.removeObject(forKey: key)
    r.record("removed", s.synchronize())
}
