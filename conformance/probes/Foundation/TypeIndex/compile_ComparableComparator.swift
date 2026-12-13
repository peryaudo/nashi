// SPDX-License-Identifier: Apache-2.0
// Compile probe of ComparableComparator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ComparableComparator(_ r: Recorder) {
    let type: Any.Type = ComparableComparator<Int>.self
    _ = type
    r.record("compiled", true)
}
