// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_description_shape(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.description_shape"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set("description marker", forKey: key)
    let value = s.description.replacingOccurrences(of: "0x[0-9a-fA-F]+", with: "<address>", options: .regularExpression)
    r.record("description", value)
}
