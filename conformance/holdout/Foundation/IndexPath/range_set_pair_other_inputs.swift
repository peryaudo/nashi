// SPDX-License-Identifier: Apache-2.0
// range replacement on short paths, other inputs.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_range_set_pair_other_inputs(_ r: Recorder) {
    var insert: IndexPath = [40, 50]
    insert[1..<1] = [41, 42, 43, 44]
    var tail: IndexPath = [40, 50]
    tail[1..<2] = [60, 70]
    var single: IndexPath = [40]
    single[0..<0] = [30, 20]
    r.record("insert", Array(insert))
    r.record("tail", Array(tail))
    r.record("single", Array(single))
}
