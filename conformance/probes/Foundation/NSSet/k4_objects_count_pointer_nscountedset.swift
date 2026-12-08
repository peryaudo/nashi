// SPDX-License-Identifier: Apache-2.0
// K4: NSCountedSet(objects:count:) with a pointer from withUnsafeBufferPointer: whether it builds; class and count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_k4_objects_count_pointer_nscountedset(_ r: Recorder) {
    let objs: [AnyObject] = [str("a"), str("b"), str("c")]
    let s = objs.withUnsafeBufferPointer { NSCountedSet(objects: $0.baseAddress!, count: $0.count) }
    r.record("is_class", kind(s, NSCountedSet.self))
    r.record("count", s.count)
}
