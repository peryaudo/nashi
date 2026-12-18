// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_gentle_rain_slope(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.gentle_rain_slope"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let input = NSMutableString(string: "seed")
    s.set(input as Any?, forKey: key)
    input.append("leaf")
    r.record("contents", s.string(forKey: key))
}
