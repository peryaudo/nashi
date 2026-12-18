// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_NSUbiquitousKeyValueStoreAccountChange(_ r: Recorder) {
    let member: () -> Int = { NSUbiquitousKeyValueStoreAccountChange }
    _ = member
    r.record("compiled", true)
}
