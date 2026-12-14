// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func compare<C: SortComparator>(_ source: C, _ a: C.Compared, _ b: C.Compared) -> ComparisonResult {
    var comparator = source
    comparator.order = comparator.order == .forward ? .reverse : .forward
    return comparator.compare(a, b)
}

func probe_Foundation_SortDescriptor_compile_protocol_members(_ r: Recorder) {
    _ = compare(ComparableComparator<Int>(), 1, 2)
    r.record("compiled", true)
}
