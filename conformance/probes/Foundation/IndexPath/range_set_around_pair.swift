// SPDX-License-Identifier: Apache-2.0
// Unspecified (U45): the range replacements next to inserting at 1..<1 on a two-node path.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_range_set_around_pair(_ r: Recorder) {
    var single: IndexPath = [5]
    single[0..<0] = [6, 7]
    var front: IndexPath = [1, 2]
    front[0..<0] = [7, 8]
    var all: IndexPath = [1, 2]
    all[0..<2] = [7]
    var three: IndexPath = [1, 2, 3]
    three[1..<1] = [7, 8]
    r.record("singleFront", Array(single))
    r.record("pairFront", Array(front))
    r.record("pairAll", Array(all))
    r.record("threeMiddle", Array(three))
}
