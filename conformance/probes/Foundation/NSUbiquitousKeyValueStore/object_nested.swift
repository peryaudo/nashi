// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_object_nested(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.object_nested"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let value: [String: Any] = ["array": ["a", ["b": "c"]], "emptyArray": [String](), "emptyDictionary": [String: String](), "emptyString": ""]
    s.set(value as Any?, forKey: key)
    r.record("object", s.object(forKey: key))
    r.record("dictionary", s.dictionaryRepresentation[key])
}
