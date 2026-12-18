// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_set_Int64(_ r: Recorder) {
    let member: (NSUbiquitousKeyValueStore) -> (Int64, String) -> Void = NSUbiquitousKeyValueStore.set(_:forKey:)
    _ = member
    r.record("compiled", true)
}
