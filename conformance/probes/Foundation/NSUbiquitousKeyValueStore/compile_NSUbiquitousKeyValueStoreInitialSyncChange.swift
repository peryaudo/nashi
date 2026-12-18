// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_NSUbiquitousKeyValueStoreInitialSyncChange(_ r: Recorder) {
    let member: () -> Int = { NSUbiquitousKeyValueStoreInitialSyncChange }
    _ = member
    r.record("compiled", true)
}
