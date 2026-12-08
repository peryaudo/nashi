// SPDX-License-Identifier: Apache-2.0
// K2: whether NSMutableOrderedSet(objects:count:) builds with a non-optional pointer.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k2_objects_count_nonoptional_mutable(_ r: Recorder) {
    let a: [AnyObject] = [NSString(string: "a"), NSString(string: "b")]
    let f: () -> Void = {
        a.withUnsafeBufferPointer { b in
            let p: UnsafePointer<AnyObject> = b.baseAddress!
            let s = NSMutableOrderedSet(objects: p, count: 2)
            _ = s
        }
    }
    _ = f
    r.record("compiled", true)
}
