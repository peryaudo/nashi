// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_dictionary_initial(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let keys = s.dictionaryRepresentation.keys.sorted()
    r.record("count", keys.count)
    r.record("keys", keys)
}
