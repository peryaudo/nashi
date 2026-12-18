// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_set_Array(_ r: Recorder) {
    let member: (NSUbiquitousKeyValueStore) -> ([Any]?, String) -> Void = NSUbiquitousKeyValueStore.set(_:forKey:)
    _ = member
    r.record("compiled", true)
}
