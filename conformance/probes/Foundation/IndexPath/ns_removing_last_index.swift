// SPDX-License-Identifier: Apache-2.0
// removingLastIndex results.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_removing_last_index(_ r: Recorder) {
    let objs: [NSIndexPath] = [NSIndexPath(), NSIndexPath(index: 1), NSIndexPath(indexes: [1, 2], length: 2), NSIndexPath(indexes: [1, 2, 3], length: 3)]
    r.record("removed", objs.map { Array($0.removingLastIndex()) })
}
