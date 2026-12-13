// SPDX-License-Identifier: Apache-2.0
// Compile probe of SortComparator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_SortComparator(_ r: Recorder) {
    let type: Any.Type = (any SortComparator).self
    _ = type
    r.record("compiled", true)
}
