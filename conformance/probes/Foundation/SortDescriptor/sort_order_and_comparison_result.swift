// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_sort_order_and_comparison_result(_ r: Recorder) {
    let a = ComparableComparator<Int>(order: .forward)
    let b = ComparableComparator<Int>(order: .reverse)
    r.record("forward", [a.compare(0, 1) == .orderedAscending, a.compare(0, 0) == .orderedSame,
        a.compare(1, 0) == .orderedDescending])
    r.record("reverse", [b.compare(0, 1) == .orderedDescending, b.compare(0, 0) == .orderedSame,
        b.compare(1, 0) == .orderedAscending])
}
