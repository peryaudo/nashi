// SPDX-License-Identifier: Apache-2.0
// Unspecified (U45): replacing the second node of a two-node path with two or more nodes.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_range_set_pair_replace_tail(_ r: Recorder) {
    var two: IndexPath = [1, 2]
    two[1..<2] = [7, 8]
    var three: IndexPath = [1, 2]
    three[1..<2] = [7, 8, 9]
    r.record("replaceWithTwo", Array(two))
    r.record("replaceWithThree", Array(three))
}
