// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_defaults_separation(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.defaults_separation"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let defaults = UserDefaults.standard
    let previous = defaults.object(forKey: key)
    defer { defaults.set(previous, forKey: key) }
    defaults.removeObject(forKey: key)
    s.set("ubiquitous", forKey: key)
    r.record("throughDefaults", defaults.string(forKey: key))
    s.removeObject(forKey: key)
    defaults.set("local", forKey: key)
    r.record("throughStore", s.string(forKey: key))
}
