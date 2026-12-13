// SPDX-License-Identifier: Apache-2.0
// the four operators over the same pairs.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_comparison_operators(_ r: Recorder) {
    let pairs: [(IndexPath, IndexPath)] = [([], []), ([], [0]), ([1], [1, 0]), ([1, 2], [1, 3]), ([2], [1, 9]), ([-1], [0]), ([Int.min], [Int.max])]
    r.record("lt", pairs.map { $0.0 < $0.1 })
    r.record("le", pairs.map { $0.0 <= $0.1 })
    r.record("gt", pairs.map { $0.0 > $0.1 })
    r.record("ge", pairs.map { $0.0 >= $0.1 })
}
