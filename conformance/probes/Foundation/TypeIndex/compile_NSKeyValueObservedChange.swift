// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservedChange: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyValueObservedChange(_ r: Recorder) {
    let type: Any.Type = NSKeyValueObservedChange<Int>.self
    _ = type
    r.record("compiled", true)
}
