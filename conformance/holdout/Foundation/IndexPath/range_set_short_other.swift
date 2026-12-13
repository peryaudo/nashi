// SPDX-License-Identifier: Apache-2.0
// range replacement and reading on short paths, other inputs.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_range_set_short_other(_ r: Recorder) {
    var single: IndexPath = [40]
    single[0..<0] = [30, 20]
    var tail: IndexPath = [40, 50]
    tail[1..<2] = [60, 70, 80]
    var all: IndexPath = [40, 50]
    all[0..<2] = [90]
    let pair: IndexPath = [40, 50]
    r.record("single", Array(single))
    r.record("tail", Array(tail))
    r.record("all", Array(all))
    r.record("read", Array(pair[1..<1]))
}
