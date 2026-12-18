// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_NSUbiquitousKeyValueStoreChangedKeysKey(_ r: Recorder) {
    let member: () -> String = { NSUbiquitousKeyValueStoreChangedKeysKey }
    _ = member
    r.record("compiled", true)
}
