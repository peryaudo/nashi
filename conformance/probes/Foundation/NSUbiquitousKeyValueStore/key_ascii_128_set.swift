// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_key_ascii_128_set(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = String(repeating: "a", count: 128)
    s.set("length", forKey: key)
    r.record("value", s.string(forKey: key))
    s.removeObject(forKey: key)
}
