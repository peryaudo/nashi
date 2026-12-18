// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_synchronize(_ r: Recorder) {
    let member: (NSUbiquitousKeyValueStore) -> () -> Bool = NSUbiquitousKeyValueStore.synchronize
    _ = member
    r.record("compiled", true)
}
