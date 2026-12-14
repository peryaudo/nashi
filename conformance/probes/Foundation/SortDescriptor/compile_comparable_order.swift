// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private typealias RowKey = Int

func probe_Foundation_SortDescriptor_compile_comparable_order(_ r: Recorder) {
    var comparator = ComparableComparator<RowKey>()
    let previous: SortOrder = comparator.order
    comparator.order = previous
    r.record("compiled", true)
}
