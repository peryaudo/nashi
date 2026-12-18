// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_dictionary_wrong_kind(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.dictionary_wrong_kind"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set([1, 2] as [Any], forKey: key)
    r.record("converted", s.dictionary(forKey: key) as? [String: String])
}
