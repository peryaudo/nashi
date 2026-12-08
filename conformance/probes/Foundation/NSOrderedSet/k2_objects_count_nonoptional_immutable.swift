// SPDX-License-Identifier: Apache-2.0
// K2: whether NSOrderedSet(objects:count:) builds with a non-optional pointer.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k2_objects_count_nonoptional_immutable(_ r: Recorder) {
    let a: [AnyObject] = [NSString(string: "a"), NSString(string: "b")]
    let f: () -> Void = {
        a.withUnsafeBufferPointer { b in
            let p: UnsafePointer<AnyObject> = b.baseAddress!
            let s = NSOrderedSet(objects: p, count: 2)
            _ = s
        }
    }
    _ = f
    r.record("compiled", true)
}
