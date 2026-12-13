// SPDX-License-Identifier: Apache-2.0
// Unspecified (U45): inserting before the second node of a two-node path through the range subscript.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_range_set_pair_insert(_ r: Recorder) {
    var two: IndexPath = [1, 2]
    two[1..<1] = [7, 8]
    var three: IndexPath = [1, 2]
    three[1..<1] = [7, 8, 9]
    r.record("insertTwo", Array(two))
    r.record("insertThree", Array(three))
}
