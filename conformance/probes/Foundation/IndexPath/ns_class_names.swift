// SPDX-License-Identifier: Apache-2.0
// class of NSIndexPath objects by origin.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_class_names(_ r: Recorder) {
    let objs: [NSIndexPath] = [NSIndexPath(), NSIndexPath(index: 1), NSIndexPath(indexes: [1, 2], length: 2), NSIndexPath(indexes: [1, 2, 3], length: 3)]
    r.record("names", objs.map { NSStringFromClass(type(of: $0)) })
    r.record("exact", objs.map { type(of: $0) == NSIndexPath.self })
    let bridged: [NSIndexPath] = [IndexPath(), [1], [1, 2], [1, 2, 3]].map { $0 as NSIndexPath }
    r.record("bridgedNames", bridged.map { NSStringFromClass(type(of: $0)) })
}
