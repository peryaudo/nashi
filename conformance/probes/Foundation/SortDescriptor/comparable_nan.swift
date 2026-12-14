// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_comparable_nan(_ r: Recorder) {
    let comparator = ComparableComparator<Double>()
    r.record("results", [comparator.compare(.nan, 1).rawValue, comparator.compare(1, .nan).rawValue])
}
