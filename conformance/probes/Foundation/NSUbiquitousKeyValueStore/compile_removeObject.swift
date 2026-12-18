// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_removeObject(_ r: Recorder) {
    let member: (NSUbiquitousKeyValueStore) -> (String) -> Void = NSUbiquitousKeyValueStore.removeObject(forKey:)
    _ = member
    r.record("compiled", true)
}
