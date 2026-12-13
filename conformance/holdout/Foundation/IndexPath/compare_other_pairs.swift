// SPDX-License-Identifier: Apache-2.0
// compare with other pairs.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compare_other_pairs(_ r: Recorder) {
    let pairs: [(IndexPath, IndexPath)] = [([0, 0, 1], [0, 0]), ([3, 4], [3, 4]), ([7], [8, 0, 0]), ([5, -2], [5, -3]), ([0], [])]
    r.record("forward", pairs.map { $0.0.compare($0.1).rawValue })
    r.record("lt", pairs.map { $0.0 < $0.1 })
}
