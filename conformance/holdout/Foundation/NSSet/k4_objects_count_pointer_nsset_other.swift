// SPDX-License-Identifier: Apache-2.0
// K4: NSSet(objects:count:) with a pointer to four numbers: class and count.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_k4_objects_count_pointer_nsset_other(_ r: Recorder) {
    let objs: [AnyObject] = [num(1), num(2), num(3), num(4)]
    let s = objs.withUnsafeBufferPointer { NSSet(objects: $0.baseAddress!, count: $0.count) }
    r.record("is_class", kind(s, NSSet.self))
    r.record("count", s.count)
}
