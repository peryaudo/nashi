// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_double(_ r: Recorder) {
    let member: (NSUbiquitousKeyValueStore) -> (String) -> Double = NSUbiquitousKeyValueStore.double(forKey:)
    _ = member
    r.record("compiled", true)
}
