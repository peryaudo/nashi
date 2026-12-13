// SPDX-License-Identifier: Apache-2.0
// Unspecified (U45): range replacement on empty, one-node and two-node paths that changes the length.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_range_set_short_paths(_ r: Recorder) {
    var empty = IndexPath()
    empty[0..<0] = [1, 2]
    var single: IndexPath = [5]
    single[1..<1] = [6, 7]
    var replaced: IndexPath = [5]
    replaced[0..<1] = [6, 7, 8]
    var head: IndexPath = [1, 2]
    head[0..<1] = [7, 8]
    var end: IndexPath = [1, 2]
    end[2..<2] = [7, 8]
    r.record("empty", Array(empty))
    r.record("singleAppend", Array(single))
    r.record("singleReplace", Array(replaced))
    r.record("pairHead", Array(head))
    r.record("pairEnd", Array(end))
}
