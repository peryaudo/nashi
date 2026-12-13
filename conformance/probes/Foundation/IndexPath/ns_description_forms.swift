// SPDX-License-Identifier: Apache-2.0
// description of NSIndexPath objects.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_description_forms(_ r: Recorder) {
    let objs: [NSIndexPath] = [NSIndexPath(), NSIndexPath(index: 0), NSIndexPath(indexes: [1, 2], length: 2), NSIndexPath(indexes: [1, 2, 3], length: 3)]
    r.record("description", objs.map { $0.description })
}
