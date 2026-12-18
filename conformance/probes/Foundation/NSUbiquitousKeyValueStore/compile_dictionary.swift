// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_dictionary(_ r: Recorder) {
    let member: (NSUbiquitousKeyValueStore) -> (String) -> [String: Any]? = NSUbiquitousKeyValueStore.dictionary(forKey:)
    _ = member
    r.record("compiled", true)
}
