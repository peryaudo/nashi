// SPDX-License-Identifier: Apache-2.0
// NSIndexPath.compare over the pairs and its agreement with IndexPath.compare.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_compare_pairs(_ r: Recorder) {
    let pairs: [(IndexPath, IndexPath)] = [([], []), ([], [0]), ([1], [1, 0]), ([1, 2], [1, 3]), ([2], [1, 9]), ([-1], [0]), ([Int.min], [Int.max])]
    r.record("ns", pairs.map { ($0.0 as NSIndexPath).compare($0.1).rawValue })
    r.record("swapped", pairs.map { ($0.1 as NSIndexPath).compare($0.0).rawValue })
    r.record("agree", pairs.map { ($0.0 as NSIndexPath).compare($0.1) == $0.0.compare($0.1) })
}
