// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_array(_ r: Recorder) {
    let member: (NSUbiquitousKeyValueStore) -> (String) -> [Any]? = NSUbiquitousKeyValueStore.array(forKey:)
    _ = member
    r.record("compiled", true)
}
