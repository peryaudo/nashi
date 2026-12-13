// SPDX-License-Identifier: Apache-2.0
// debugDescription of NSIndexPath objects.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_debug_description_forms(_ r: Recorder) {
    let objs: [NSIndexPath] = [NSIndexPath(), NSIndexPath(index: 0), NSIndexPath(indexes: [1, 2], length: 2), NSIndexPath(indexes: [1, 2, 3], length: 3)]
    r.record("debugDescription", objs.map { $0.debugDescription })
}
