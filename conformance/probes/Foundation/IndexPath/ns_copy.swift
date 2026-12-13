// SPDX-License-Identifier: Apache-2.0
// copy() of NSIndexPath.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_copy(_ r: Recorder) {
    let objs: [NSIndexPath] = [NSIndexPath(), NSIndexPath(index: 3), NSIndexPath(indexes: [1, 2, 3], length: 3)]
    r.record("same", objs.map { ($0.copy() as AnyObject) === $0 })
    r.record("class", objs.map { NSStringFromClass(type(of: $0.copy() as AnyObject)) })
    r.record("equal", objs.map { ($0.copy() as! NSIndexPath) == $0 })
}
