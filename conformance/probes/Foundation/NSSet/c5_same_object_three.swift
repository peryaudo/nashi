// SPDX-License-Identifier: Apache-2.0
// C5: init(objects:count:) with a buffer holding the same object three times: count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_c5_same_object_three(_ r: Recorder) {
    let o = str("a")
    let objs: [AnyObject] = [o, o, o]
    let s = objs.withUnsafeBufferPointer { NSSet(objects: $0.baseAddress!, count: 3) }
    r.record("count", s.count)
}
