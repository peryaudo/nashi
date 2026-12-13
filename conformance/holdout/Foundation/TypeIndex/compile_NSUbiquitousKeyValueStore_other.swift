// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSUbiquitousKeyValueStore as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSUbiquitousKeyValueStore_other(_ r: Recorder) {
    let type: Any.Type = NSUbiquitousKeyValueStore.self
    r.record("isType", type == type)
}
