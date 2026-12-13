// SPDX-License-Identifier: Apache-2.0
// compare(_:) over the memo's pairs as raw values.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compare_pairs_ascending_same_descending(_ r: Recorder) {
    let pairs: [(IndexPath, IndexPath)] = [([], []), ([], [0]), ([1], [1, 0]), ([1, 2], [1, 3]), ([2], [1, 9]), ([-1], [0]), ([Int.min], [Int.max])]
    r.record("forward", pairs.map { $0.0.compare($0.1).rawValue })
    r.record("swapped", pairs.map { $0.1.compare($0.0).rawValue })
}
