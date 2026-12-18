// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_dictionary_boundary(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.dictionary_boundary"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(([:] as [String: Any]), forKey: key)
    r.record("boundary", s.dictionary(forKey: key) as? [String: String])
}
