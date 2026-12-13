// SPDX-License-Identifier: Apache-2.0
// sorting a list of paths gives depth-first order.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_sorted_depth_first_order(_ r: Recorder) {
    let ps: [IndexPath] = [[2], [1, 5], [1], [], [1, 0, 0], [0, 9]]
    r.record("sorted", ps.sorted().map { Array($0) })
}
