// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSUbiquitousKeyValueStore: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSUbiquitousKeyValueStore(_ r: Recorder) {
    let type: AnyObject.Type = NSUbiquitousKeyValueStore.self
    _ = type
    r.record("compiled", true)
}
