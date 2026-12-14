// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_sort_single(_ r: Recorder) {
    var values = [1]
    values.sort(using: ComparableComparator<Int>())
    r.record("compiled", true)
}
