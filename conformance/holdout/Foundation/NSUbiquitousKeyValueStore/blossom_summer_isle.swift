// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_blossom_summer_isle(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.blossom_summer_isle"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let value: [String: Any] = ["array": ["q", ["b": "z"]], "emptyArray": [String](), "emptyDictionary": [String: String](), "emptyString": ""]
    s.set(value as Any?, forKey: key)
    r.record("object", s.object(forKey: key))
    r.record("dictionary", s.dictionaryRepresentation[key])
}
