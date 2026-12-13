// SPDX-License-Identifier: Apache-2.0
// operators with swapped operands.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_comparison_operators_swapped(_ r: Recorder) {
    let pairs: [(IndexPath, IndexPath)] = [([], []), ([], [0]), ([1], [1, 0]), ([1, 2], [1, 3]), ([2], [1, 9]), ([-1], [0]), ([Int.min], [Int.max])]
    r.record("lt", pairs.map { $0.1 < $0.0 })
    r.record("le", pairs.map { $0.1 <= $0.0 })
    r.record("gt", pairs.map { $0.1 > $0.0 })
    r.record("ge", pairs.map { $0.1 >= $0.0 })
}
