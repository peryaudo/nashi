// SPDX-License-Identifier: Apache-2.0
// Unspecified (U45): reading the empty range before the second node of a two-node path.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_range_get_pair_middle(_ r: Recorder) {
    let two: IndexPath = [1, 2]
    let middle = two[1..<1]
    r.record("read", Array(middle))
    r.record("receiver", Array(two))
}
