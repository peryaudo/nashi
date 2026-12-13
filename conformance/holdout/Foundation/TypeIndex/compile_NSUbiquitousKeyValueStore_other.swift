// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSUbiquitousKeyValueStore through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSUbiquitousKeyValueStore_other(_ r: Recorder) {
    r.record("name", String(describing: NSUbiquitousKeyValueStore.self))
}
