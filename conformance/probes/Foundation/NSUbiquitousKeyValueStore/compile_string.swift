// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_string(_ r: Recorder) {
    let member: (NSUbiquitousKeyValueStore) -> (String) -> String? = NSUbiquitousKeyValueStore.string(forKey:)
    _ = member
    r.record("compiled", true)
}
