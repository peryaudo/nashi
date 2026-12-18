// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_bool(_ r: Recorder) {
    let member: (NSUbiquitousKeyValueStore) -> (String) -> Bool = NSUbiquitousKeyValueStore.bool(forKey:)
    _ = member
    r.record("compiled", true)
}
