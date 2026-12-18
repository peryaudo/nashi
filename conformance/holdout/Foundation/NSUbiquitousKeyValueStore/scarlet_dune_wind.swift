// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_scarlet_dune_wind(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.scarlet_dune_wind"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let date = Date(timeIntervalSinceReferenceDate: 8.987654321)
    s.set(date as Any?, forKey: key)
    r.record("object", (s.object(forKey: key) as? Date).map { String($0.timeIntervalSinceReferenceDate.bitPattern) })
    r.record("dictionary", (s.dictionaryRepresentation[key] as? Date).map { String($0.timeIntervalSinceReferenceDate.bitPattern) })
}
