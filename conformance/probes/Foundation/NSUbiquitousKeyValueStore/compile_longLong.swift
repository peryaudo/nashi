// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_longLong(_ r: Recorder) {
    let member: (NSUbiquitousKeyValueStore) -> (String) -> Int64 = NSUbiquitousKeyValueStore.longLong(forKey:)
    _ = member
    r.record("compiled", true)
}
