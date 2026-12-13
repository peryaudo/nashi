// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSHashTable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSHashTable(_ r: Recorder) {
    let type: AnyObject.Type = NSHashTable<AnyObject>.self
    _ = type
    r.record("compiled", true)
}
