// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_NSUbiquitousKeyValueStoreChangeReasonKey(_ r: Recorder) {
    let member: () -> String = { NSUbiquitousKeyValueStoreChangeReasonKey }
    _ = member
    r.record("compiled", true)
}
