// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_comparable_order(_ r: Recorder) {
    var comparator = ComparableComparator<Int>()
    let results = [comparator.compare(1, 2), comparator.compare(2, 1), comparator.compare(1, 1)]
    comparator.order = .reverse
    r.record("results", (results + [comparator.compare(1, 2), comparator.compare(1, 1)]).map(\.rawValue))
}
