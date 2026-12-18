// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_data(_ r: Recorder) {
    let member: (NSUbiquitousKeyValueStore) -> (String) -> Data? = NSUbiquitousKeyValueStore.data(forKey:)
    _ = member
    r.record("compiled", true)
}
