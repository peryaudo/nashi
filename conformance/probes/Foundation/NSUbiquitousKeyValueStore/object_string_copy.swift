// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_object_string_copy(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.object_string_copy"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let input = NSMutableString(string: "original")
    s.set(input as Any?, forKey: key)
    input.append("changed")
    r.record("contents", s.string(forKey: key))
}
