// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_set_Dictionary(_ r: Recorder) {
    let member: (NSUbiquitousKeyValueStore) -> ([String: Any]?, String) -> Void = NSUbiquitousKeyValueStore.set(_:forKey:)
    _ = member
    r.record("compiled", true)
}
