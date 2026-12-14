// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_sorted_single(_ r: Recorder) {
    let _: [Int] = [1].sorted(using: ComparableComparator<Int>())
    r.record("compiled", true)
}
