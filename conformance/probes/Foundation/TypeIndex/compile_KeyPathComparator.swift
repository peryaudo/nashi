// SPDX-License-Identifier: Apache-2.0
// Compile probe of KeyPathComparator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_KeyPathComparator(_ r: Recorder) {
    let type: Any.Type = KeyPathComparator<String>.self
    _ = type
    r.record("compiled", true)
}
