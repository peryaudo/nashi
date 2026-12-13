// SPDX-License-Identifier: Apache-2.0
// Compile probe of SortComparator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_SortComparator(_ r: Recorder) {
    func check<T: SortComparator>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
