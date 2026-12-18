// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_object(_ r: Recorder) {
    let member: (NSUbiquitousKeyValueStore) -> (String) -> Any? = NSUbiquitousKeyValueStore.object(forKey:)
    _ = member
    r.record("compiled", true)
}
