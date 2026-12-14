// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_comparable_infinity(_ r: Recorder) {
    let comparator = ComparableComparator<Double>()
    let pairs: [(Double, Double)] = [(-.infinity, 1), (.infinity, 1), (-.infinity, .infinity), (.infinity, .infinity)]
    r.record("results", pairs.map { comparator.compare($0.0, $0.1).rawValue })
}
