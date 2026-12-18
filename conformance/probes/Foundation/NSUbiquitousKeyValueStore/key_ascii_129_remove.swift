// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_key_ascii_129_remove(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = String(repeating: "a", count: 129)
    s.removeObject(forKey: key)
    r.record("returned", true)
}
