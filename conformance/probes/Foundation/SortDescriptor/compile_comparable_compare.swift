// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private typealias RowKey = Int

func probe_Foundation_SortDescriptor_compile_comparable_compare(_ r: Recorder) {
    let compare: (Int, Int) -> ComparisonResult = ComparableComparator<RowKey>().compare
    _ = compare
    r.record("compiled", true)
}
